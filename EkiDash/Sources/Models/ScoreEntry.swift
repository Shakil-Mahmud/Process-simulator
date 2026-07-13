import Foundation

struct ScoreEntry: Identifiable, Codable, Equatable {
    var id: String = UUID().uuidString
    let routeID: String
    let playerName: String
    let score: Int
    let rideDurationSeconds: Double
    let topSpeedKmh: Double
    let perfectStop: Bool
    let date: Date

    static func == (lhs: ScoreEntry, rhs: ScoreEntry) -> Bool {
        lhs.id == rhs.id
    }
}
