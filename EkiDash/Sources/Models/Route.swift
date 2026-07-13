import Foundation

/// A directed station-to-station segment. Every ride and every leaderboard
/// is keyed by a `RouteID`, so "Tokyo -> Shinagawa" and "Shinagawa -> Tokyo"
/// are tracked separately.
struct RouteID: Hashable, Codable {
    let originID: String
    let destinationID: String

    var rawValue: String { "\(originID)__\(destinationID)" }
}

struct TrainRoute: Identifiable {
    let origin: Station
    let destination: Station

    var id: String { routeID.rawValue }

    var routeID: RouteID {
        RouteID(originID: origin.id, destinationID: destination.id)
    }

    var displayName: String {
        "\(origin.name) → \(destination.name)"
    }

    /// Straight-line distance in meters. Used only as a fallback estimate
    /// when live GPS speed samples are unavailable (e.g. underground).
    var approximateDistanceMeters: Double {
        origin.location.distance(from: destination.location)
    }
}
