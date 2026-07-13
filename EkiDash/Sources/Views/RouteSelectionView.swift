import SwiftUI
import UIKit

struct RouteSelectionView: View {
    @EnvironmentObject private var rideManager: RideManager

    @State private var origin: Station?
    @State private var destination: Station?
    @State private var pickingOrigin = false
    @State private var pickingDestination = false
    @State private var showPermissionAlert = false

    private var route: TrainRoute? {
        guard let origin, let destination else { return nil }
        return TrainRoute(origin: origin, destination: destination)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                header

                VStack(spacing: 12) {
                    stationRow(label: "From", station: origin) { pickingOrigin = true }
                    swapButton
                    stationRow(label: "To", station: destination) { pickingDestination = true }
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))

                if let route {
                    routePreview(route)
                }

                Button {
                    startRide()
                } label: {
                    Text("Start Ride")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(route == nil ? Theme.subtitle.opacity(0.3) : Theme.accent)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .disabled(route == nil)

                Text("EkiDash tracks your ride's real GPS speed to power the mini-game, and uses your destination station to know when the round ends. Location access is used only while a ride is active.")
                    .font(.footnote)
                    .foregroundStyle(Theme.subtitle)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding()
        }
        .navigationTitle("EkiDash")
        .sheet(isPresented: $pickingOrigin) {
            StationPickerView(title: "Boarding station", excluding: destination) { origin = $0 }
        }
        .sheet(isPresented: $pickingDestination) {
            StationPickerView(title: "Destination station", excluding: origin) { destination = $0 }
        }
        .alert("Location Access Needed", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("EkiDash needs location access while riding to measure the train's speed and detect your arrival station.")
        }
        .onAppear { rideManager.locationManager.requestPermission() }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("駅ダッシュ")
                .font(.system(size: 34, weight: .bold))
            Text("Turn every train ride into a race")
                .font(.subheadline)
                .foregroundStyle(Theme.subtitle)
        }
        .padding(.top, 12)
    }

    private func stationRow(label: String, station: Station?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(Theme.subtitle)
                    .frame(width: 44, alignment: .leading)
                VStack(alignment: .leading) {
                    Text(station?.name ?? "Choose station")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(station == nil ? Theme.subtitle : .primary)
                    if let station {
                        Text(station.line)
                            .font(.caption)
                            .foregroundStyle(Theme.subtitle)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.subtitle)
            }
        }
    }

    private var swapButton: some View {
        Button {
            swap(&origin, &destination)
        } label: {
            Image(systemName: "arrow.up.arrow.down.circle.fill")
                .font(.title2)
                .foregroundStyle(Theme.accent)
        }
    }

    private func routePreview(_ route: TrainRoute) -> some View {
        HStack {
            Image(systemName: "point.topleft.down.curvedto.point.bottomright.up")
                .foregroundStyle(Theme.mint)
            Text(String(format: "≈ %.1f km straight-line", route.approximateDistanceMeters / 1000))
                .font(.footnote)
                .foregroundStyle(Theme.subtitle)
        }
    }

    private func startRide() {
        guard let route else { return }
        if rideManager.locationManager.authorizationStatus == .denied {
            showPermissionAlert = true
            return
        }
        rideManager.selectRoute(route)
        rideManager.startRide()
    }
}
