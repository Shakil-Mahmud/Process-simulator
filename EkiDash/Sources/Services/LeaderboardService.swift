import CloudKit
import Foundation

/// Per-route leaderboards backed by the public CloudKit database, so no
/// custom server is required. Each `ScoreEntry` is stored as a CKRecord in
/// the "RouteScore" record type with a queryable `routeID` field; scores
/// for a route are fetched sorted descending.
///
/// Requires an iCloud container configured in the app target (see
/// project.yml) and `com.apple.developer.icloud-services: CloudKit`.
actor LeaderboardService {

    enum LeaderboardError: Error {
        case notSignedIntoiCloud
        case cloudKitFailure(Error)
    }

    private let recordType = "RouteScore"
    private let container: CKContainer
    private var database: CKDatabase { container.publicCloudDatabase }

    static let shared = LeaderboardService()

    init(containerIdentifier: String? = nil) {
        if let containerIdentifier {
            container = CKContainer(identifier: containerIdentifier)
        } else {
            container = CKContainer.default()
        }
    }

    func submit(_ entry: ScoreEntry) async throws {
        let record = CKRecord(recordType: recordType, recordID: CKRecord.ID(recordName: entry.id))
        record["routeID"] = entry.routeID as CKRecordValue
        record["playerName"] = entry.playerName as CKRecordValue
        record["score"] = entry.score as CKRecordValue
        record["rideDurationSeconds"] = entry.rideDurationSeconds as CKRecordValue
        record["topSpeedKmh"] = entry.topSpeedKmh as CKRecordValue
        record["perfectStop"] = (entry.perfectStop ? 1 : 0) as CKRecordValue
        record["date"] = entry.date as CKRecordValue

        do {
            _ = try await database.save(record)
        } catch let error as CKError where error.code == .notAuthenticated {
            throw LeaderboardError.notSignedIntoiCloud
        } catch {
            throw LeaderboardError.cloudKitFailure(error)
        }
    }

    func topScores(forRouteID routeID: String, limit: Int = 50) async throws -> [ScoreEntry] {
        let predicate = NSPredicate(format: "routeID == %@", routeID)
        let query = CKQuery(recordType: recordType, predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "score", ascending: false)]

        do {
            let (matchResults, _) = try await database.records(matching: query, resultsLimit: limit)
            return matchResults.compactMap { _, result in
                guard case .success(let record) = result else { return nil }
                return ScoreEntry(record: record)
            }
        } catch let error as CKError where error.code == .notAuthenticated {
            throw LeaderboardError.notSignedIntoiCloud
        } catch {
            throw LeaderboardError.cloudKitFailure(error)
        }
    }

    /// Best-effort local rank so the result screen can show "#3 on this
    /// route" immediately, without waiting on a second round-trip.
    func rank(of entry: ScoreEntry, among scores: [ScoreEntry]) -> Int? {
        scores.sorted { $0.score > $1.score }.firstIndex(of: entry).map { $0 + 1 }
    }
}

private extension ScoreEntry {
    init?(record: CKRecord) {
        guard
            let routeID = record["routeID"] as? String,
            let playerName = record["playerName"] as? String,
            let score = record["score"] as? Int,
            let duration = record["rideDurationSeconds"] as? Double,
            let topSpeed = record["topSpeedKmh"] as? Double,
            let date = record["date"] as? Date
        else { return nil }
        let perfectStopFlag = (record["perfectStop"] as? Int) ?? 0

        self.init(
            id: record.recordID.recordName,
            routeID: routeID,
            playerName: playerName,
            score: score,
            rideDurationSeconds: duration,
            topSpeedKmh: topSpeed,
            perfectStop: perfectStopFlag == 1,
            date: date
        )
    }
}
