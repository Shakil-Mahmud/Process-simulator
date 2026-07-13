import SwiftUI

struct LeaderboardView: View {
    let route: TrainRoute
    var showsCloseButton: Bool = true

    @Environment(\.dismiss) private var dismiss
    @State private var scores: [ScoreEntry] = []
    @State private var isLoading = true
    @State private var loadError: String?

    var body: some View {
        List {
            if let loadError {
                Text(loadError)
                    .font(.footnote)
                    .foregroundStyle(Theme.subtitle)
            }
            ForEach(Array(mergedScores.enumerated()), id: \.element.id) { index, entry in
                LeaderboardRowView(rank: index + 1, entry: entry)
            }
            if mergedScores.isEmpty && !isLoading {
                ContentUnavailableFallback(text: "No scores yet on this route. Be the first!")
            }
        }
        .listStyle(.plain)
        .navigationTitle(route.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if showsCloseButton {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .overlay {
            if isLoading { ProgressView() }
        }
        .task { await load() }
        .refreshable { await load() }
    }

    private var mergedScores: [ScoreEntry] {
        let local = LocalScoreCache.shared.scores(forRouteID: route.routeID.rawValue)
        var combined = scores
        for entry in local where !combined.contains(where: { $0.id == entry.id }) {
            combined.append(entry)
        }
        return combined.sorted { $0.score > $1.score }
    }

    private func load() async {
        isLoading = true
        do {
            scores = try await LeaderboardService.shared.topScores(forRouteID: route.routeID.rawValue)
            loadError = nil
        } catch {
            loadError = "Showing scores saved on this device. Couldn't reach the online leaderboard."
        }
        isLoading = false
    }
}

struct LeaderboardRowView: View {
    let rank: Int
    let entry: ScoreEntry

    var body: some View {
        HStack {
            Text(medal ?? "\(rank)")
                .font(.headline)
                .frame(width: 32, alignment: .leading)
                .foregroundStyle(medal == nil ? Theme.subtitle : .primary)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.playerName).font(.body.weight(.semibold))
                Text(String(format: "%.0f km/h top speed · %02d:%02d", entry.topSpeedKmh, Int(entry.rideDurationSeconds) / 60, Int(entry.rideDurationSeconds) % 60))
                    .font(.caption)
                    .foregroundStyle(Theme.subtitle)
            }
            Spacer()
            Text("\(entry.score)")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.accent)
        }
        .padding(.vertical, 4)
        .listRowBackground(Theme.background)
    }

    private var medal: String? {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return nil
        }
    }
}

private struct ContentUnavailableFallback: View {
    let text: String
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "trophy")
                .font(.largeTitle)
                .foregroundStyle(Theme.subtitle)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(Theme.subtitle)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .listRowBackground(Theme.background)
    }
}
