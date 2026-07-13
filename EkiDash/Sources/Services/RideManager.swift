import Combine
import Foundation

enum RideState: Equatable {
    case selectingRoute
    case riding
    case arrived
}

/// Orchestrates a single ride: owns the route, the live GPS speed feed,
/// the elapsed-time clock, and the final score handoff to the leaderboard.
/// `RailRunnerScene` reads `currentSpeedKmh` every frame and reports score
/// changes back through `recordGameScore`.
@MainActor
final class RideManager: ObservableObject {

    @Published private(set) var state: RideState = .selectingRoute
    @Published private(set) var route: TrainRoute?
    @Published private(set) var elapsedSeconds: TimeInterval = 0
    @Published private(set) var currentSpeedKmh: Double = 0
    @Published private(set) var topSpeedKmh: Double = 0
    @Published private(set) var liveScore: Int = 0
    @Published private(set) var isGpsAvailable: Bool = true
    @Published private(set) var lastResult: ScoreEntry?
    @Published var submissionError: String?

    @Published var playerName: String {
        didSet { UserDefaults.standard.set(playerName, forKey: Self.playerNameKey) }
    }

    let locationManager = LocationSpeedManager()
    private var clockCancellable: AnyCancellable?
    private var rideStartDate: Date?
    private var perfectStopAchieved = false

    private static let playerNameKey = "ekidash.playerName"

    init() {
        playerName = UserDefaults.standard.string(forKey: Self.playerNameKey) ?? "Traveler"
        locationManager.onGeofenceEvent = { [weak self] event in
            guard let self else { return }
            switch event {
            case .departedOrigin:
                break // informational; ride already started explicitly
            case .arrivedAtDestination:
                self.finishRide(auto: true)
            }
        }
    }

    func selectRoute(_ route: TrainRoute) {
        self.route = route
        state = .selectingRoute
    }

    func startRide() {
        guard let route else { return }
        liveScore = 0
        elapsedSeconds = 0
        perfectStopAchieved = false
        lastResult = nil
        rideStartDate = Date()
        state = .riding

        locationManager.startTracking(route: route)
        clockCancellable = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func tick() {
        guard let rideStartDate else { return }
        elapsedSeconds = Date().timeIntervalSince(rideStartDate)
        currentSpeedKmh = locationManager.currentSpeedMps * 3.6
        topSpeedKmh = locationManager.topSpeedMps * 3.6
        isGpsAvailable = locationManager.isGpsAvailable
    }

    /// Called by RailRunnerScene whenever the player's in-game score changes.
    func recordGameScore(_ score: Int) {
        liveScore = score
    }

    func recordPerfectStop() {
        perfectStopAchieved = true
    }

    /// Ends the ride, either because the geofence detected arrival or the
    /// player tapped "We've Arrived" (e.g. underground with no GPS fix).
    func finishRide(auto: Bool) {
        guard state == .riding else { return }
        clockCancellable?.cancel()
        locationManager.stopTracking()
        state = .arrived

        guard let route else { return }
        let entry = ScoreEntry(
            routeID: route.routeID.rawValue,
            playerName: playerName,
            score: liveScore,
            rideDurationSeconds: elapsedSeconds,
            topSpeedKmh: topSpeedKmh,
            perfectStop: perfectStopAchieved,
            date: Date()
        )
        lastResult = entry
        submitToLeaderboard(entry)
    }

    private func submitToLeaderboard(_ entry: ScoreEntry) {
        Task {
            do {
                try await LeaderboardService.shared.submit(entry)
            } catch {
                self.submissionError = "Couldn't reach the leaderboard. Your score is saved on this device."
                LocalScoreCache.shared.save(entry)
            }
        }
    }

    func startOver() {
        clockCancellable?.cancel()
        locationManager.stopTracking()
        route = nil
        lastResult = nil
        submissionError = nil
        state = .selectingRoute
    }
}
