import SwiftUI

struct ResultView: View {
    @EnvironmentObject private var rideManager: RideManager
    @State private var rank: Int?
    @State private var isLoadingRank = true
    @State private var showLeaderboard = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if let route = rideManager.route {
                    Text(route.displayName)
                        .font(.headline)
                        .foregroundStyle(Theme.subtitle)
                        .padding(.top, 12)
                }

                Text("\(rideManager.lastResult?.score ?? rideManager.liveScore)")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.accent)
                Text("points")
                    .font(.subheadline)
                    .foregroundStyle(Theme.subtitle)
                    .offset(y: -12)

                if rideManager.lastResult?.perfectStop == true {
                    Label("Perfect Stop!", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.mint)
                }

                statsGrid

                if isLoadingRank {
                    ProgressView().padding(.top, 4)
                } else if let rank {
                    Text("#\(rank) on this route")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                }

                if let error = rideManager.submissionError {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(Theme.subtitle)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                VStack(spacing: 12) {
                    Button {
                        showLeaderboard = true
                    } label: {
                        Text("View Leaderboard")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.accent)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }

                    Button {
                        rideManager.startOver()
                    } label: {
                        Text("New Ride")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Theme.card)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Ride Complete")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showLeaderboard) {
            if let route = rideManager.route {
                NavigationStack {
                    LeaderboardView(route: route)
                }
            }
        }
        .task { await loadRank() }
    }

    private var statsGrid: some View {
        HStack(spacing: 0) {
            statColumn(title: "Time", value: elapsedLabel)
            statColumn(title: "Top Speed", value: String(format: "%.0f km/h", rideManager.lastResult?.topSpeedKmh ?? 0))
        }
        .padding(16)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
    }

    private func statColumn(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.weight(.semibold)).foregroundStyle(.white)
            Text(title).font(.caption).foregroundStyle(Theme.subtitle)
        }
        .frame(maxWidth: .infinity)
    }

    private var elapsedLabel: String {
        let total = Int(rideManager.lastResult?.rideDurationSeconds ?? 0)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }

    private func loadRank() async {
        guard let route = rideManager.route, let result = rideManager.lastResult else {
            isLoadingRank = false
            return
        }
        do {
            let scores = try await LeaderboardService.shared.topScores(forRouteID: route.routeID.rawValue)
            rank = await LeaderboardService.shared.rank(of: result, among: scores)
        } catch {
            rank = nil
        }
        isLoadingRank = false
    }
}
