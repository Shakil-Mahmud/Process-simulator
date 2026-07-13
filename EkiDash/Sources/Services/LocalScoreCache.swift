import Foundation

/// Offline fallback so a ride is never lost just because the train is
/// underground with no signal to reach CloudKit. Cached entries are kept
/// per-device and merged into the leaderboard view alongside live results.
final class LocalScoreCache {
    static let shared = LocalScoreCache()

    private let key = "ekidash.localScores"
    private let queue = DispatchQueue(label: "ekidash.localScoreCache")

    func save(_ entry: ScoreEntry) {
        queue.sync {
            var all = loadAll()
            all.append(entry)
            persist(all)
        }
    }

    func scores(forRouteID routeID: String) -> [ScoreEntry] {
        queue.sync {
            loadAll().filter { $0.routeID == routeID }
        }
    }

    func personalBest(forRouteID routeID: String) -> ScoreEntry? {
        scores(forRouteID: routeID).max { $0.score < $1.score }
    }

    private func loadAll() -> [ScoreEntry] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let entries = try? JSONDecoder().decode([ScoreEntry].self, from: data)
        else { return [] }
        return entries
    }

    private func persist(_ entries: [ScoreEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
