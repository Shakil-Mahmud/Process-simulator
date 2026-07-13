import SwiftUI

/// Lets a player browse any station-to-station leaderboard, not just the
/// one for their current ride — e.g. to check the record before boarding.
struct LeaderboardBrowserView: View {
    @State private var origin: Station?
    @State private var destination: Station?
    @State private var pickingOrigin = false
    @State private var pickingDestination = false

    private var route: TrainRoute? {
        guard let origin, let destination else { return nil }
        return TrainRoute(origin: origin, destination: destination)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                VStack(spacing: 12) {
                    routeButton(label: "From", station: origin) { pickingOrigin = true }
                    routeButton(label: "To", station: destination) { pickingDestination = true }
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 20))

                if let route {
                    LeaderboardView(route: route, showsCloseButton: false)
                } else {
                    Spacer()
                    Text("Pick a route to see its leaderboard")
                        .foregroundStyle(Theme.subtitle)
                    Spacer()
                }
            }
            .padding(.horizontal)
            .padding(.top)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Leaderboards")
            .sheet(isPresented: $pickingOrigin) {
                StationPickerView(title: "Boarding station", excluding: destination) { origin = $0 }
            }
            .sheet(isPresented: $pickingDestination) {
                StationPickerView(title: "Destination station", excluding: origin) { destination = $0 }
            }
        }
    }

    private func routeButton(label: String, station: Station?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(Theme.subtitle)
                    .frame(width: 44, alignment: .leading)
                Text(station?.name ?? "Choose station")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(station == nil ? Theme.subtitle : .primary)
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(Theme.subtitle)
            }
        }
    }
}
