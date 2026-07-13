import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RideFlowView()
                .tabItem { Label("Ride", systemImage: "tram.fill") }

            LeaderboardBrowserView()
                .tabItem { Label("Leaderboards", systemImage: "trophy.fill") }
        }
        .tint(Theme.accent)
    }
}

/// Switches between route selection, the live ride/game, and the result
/// screen based on `RideManager.state`.
struct RideFlowView: View {
    @EnvironmentObject private var rideManager: RideManager

    var body: some View {
        NavigationStack {
            Group {
                switch rideManager.state {
                case .selectingRoute:
                    RouteSelectionView()
                case .riding:
                    RideView()
                case .arrived:
                    ResultView()
                }
            }
            .background(Theme.background.ignoresSafeArea())
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(RideManager())
}
