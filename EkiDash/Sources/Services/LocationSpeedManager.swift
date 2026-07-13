import Combine
import CoreLocation
import Foundation

/// Wraps CoreLocation to provide the two signals the game needs:
///  1. Live train speed (m/s), smoothed, for driving gameplay difficulty.
///  2. Geofenced departure/arrival events for the currently tracked route,
///     so a ride can start/stop itself without the player fiddling with
///     buttons underground where GPS is unreliable.
@MainActor
final class LocationSpeedManager: NSObject, ObservableObject {

    enum GeofenceEvent {
        case departedOrigin
        case arrivedAtDestination
    }

    @Published private(set) var currentSpeedMps: Double = 0
    @Published private(set) var topSpeedMps: Double = 0
    @Published private(set) var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published private(set) var isGpsAvailable: Bool = true

    /// Rolling average window smooths out noisy instantaneous GPS speed
    /// samples before they hit the game engine.
    private var recentSamples: [Double] = []
    private let smoothingWindow = 4

    private let manager = CLLocationManager()
    private var originRegion: CLCircularRegion?
    private var destinationRegion: CLCircularRegion?
    private let geofenceRadiusMeters: CLLocationDistance = 150

    var onGeofenceEvent: ((GeofenceEvent) -> Void)?

    private var simulatedElapsed: TimeInterval = 0
    private var lastUpdateTimestamp: Date?
    private var gpsStalenessTimer: Timer?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        manager.activityType = .automotiveNavigation
        manager.distanceFilter = 5
        authorizationStatus = manager.authorizationStatus
    }

    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func startTracking(route: TrainRoute) {
        topSpeedMps = 0
        recentSamples.removeAll()
        simulatedElapsed = 0
        lastUpdateTimestamp = Date()

        originRegion = CLCircularRegion(
            center: route.origin.coordinate,
            radius: geofenceRadiusMeters,
            identifier: "origin_\(route.origin.id)"
        )
        destinationRegion = CLCircularRegion(
            center: route.destination.coordinate,
            radius: geofenceRadiusMeters,
            identifier: "destination_\(route.destination.id)"
        )
        destinationRegion?.notifyOnEntry = true
        destinationRegion?.notifyOnExit = false

        if let destinationRegion {
            manager.startMonitoring(for: destinationRegion)
        }
        manager.startUpdatingLocation()
        startGpsStalenessWatchdog()
    }

    func stopTracking() {
        manager.stopUpdatingLocation()
        if let destinationRegion {
            manager.stopMonitoring(for: destinationRegion)
        }
        originRegion = nil
        destinationRegion = nil
        gpsStalenessTimer?.invalidate()
        gpsStalenessTimer = nil
    }

    /// Called every ~0.5s by the ride timer as a belt-and-suspenders check
    /// so the game keeps moving even if a region-entry event never fires
    /// (common right at a terminal station or in dense urban canyons).
    private func startGpsStalenessWatchdog() {
        gpsStalenessTimer?.invalidate()
        gpsStalenessTimer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkGpsFreshness()
            }
        }
    }

    private func checkGpsFreshness() {
        guard let last = lastUpdateTimestamp else { return }
        let stale = Date().timeIntervalSince(last) > 6
        isGpsAvailable = !stale
        if stale {
            advanceSimulatedSpeed(dt: 3)
        }
    }

    /// Produces a gentle accelerate-cruise-decelerate curve so indoor/tunnel
    /// segments still feel alive instead of freezing the mini-game.
    private func advanceSimulatedSpeed(dt: TimeInterval) {
        simulatedElapsed += dt
        let cruiseMps = 16.0 // ~58 km/h, typical commuter-rail cruise speed
        let ramp = min(simulatedElapsed / 20, 1.0)
        let synthetic = cruiseMps * ramp
        pushSample(synthetic)
    }

    private func pushSample(_ speed: Double) {
        let clamped = max(0, speed)
        recentSamples.append(clamped)
        if recentSamples.count > smoothingWindow {
            recentSamples.removeFirst()
        }
        currentSpeedMps = recentSamples.reduce(0, +) / Double(recentSamples.count)
        topSpeedMps = max(topSpeedMps, currentSpeedMps)
    }
}

extension LocationSpeedManager: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        Task { @MainActor in
            self.lastUpdateTimestamp = Date()
            self.isGpsAvailable = true
            // CLLocation.speed is negative when invalid.
            let speed = location.speed >= 0 ? location.speed : 0
            self.pushSample(speed)

            if let origin = self.originRegion,
               location.distance(from: CLLocation(latitude: origin.center.latitude, longitude: origin.center.longitude)) > self.geofenceRadiusMeters {
                self.onGeofenceEvent?(.departedOrigin)
                self.originRegion = nil // fire once
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        guard region.identifier.hasPrefix("destination_") else { return }
        Task { @MainActor in
            self.onGeofenceEvent?(.arrivedAtDestination)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            self.isGpsAvailable = false
        }
    }
}
