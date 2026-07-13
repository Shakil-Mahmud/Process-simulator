import CoreGraphics
import Foundation

/// Tunable constants for RailRunnerScene, isolated here so difficulty can
/// be balanced without touching game logic.
enum GameConfig {
    /// Real-world speed range we map into gameplay scroll speed. Below
    /// minKmh (e.g. stopped at a platform) the world nearly freezes; above
    /// maxKmh (Shinkansen cruising speed) we cap so the game stays playable.
    static let minKmh: Double = 3
    static let maxKmh: Double = 260

    static let minScrollPointsPerSecond: CGFloat = 60
    static let maxScrollPointsPerSecond: CGFloat = 620

    static let minObstacleInterval: TimeInterval = 0.55
    static let maxObstacleInterval: TimeInterval = 2.2

    static let coinInterval: TimeInterval = 1.4
    static let coinScore = 10
    static let survivalScorePerSecond = 4

    static let obstaclePenalty = 25

    /// A player must have been rolling above this speed, then drop below
    /// `stopThresholdKmh`, to arm the Perfect Stop challenge.
    static let brakingArmSpeedKmh: Double = 15
    static let stopThresholdKmh: Double = 3
    static let stopChallengeWindow: TimeInterval = 2.5
    static let perfectStopBonus = 150

    /// Maps a real speed in km/h to a scroll speed in points/second using
    /// a square-root curve so low/medium speeds feel responsive while very
    /// high Shinkansen speeds don't blow past what's playable.
    static func scrollSpeed(forKmh kmh: Double) -> CGFloat {
        let clamped = min(max(kmh, minKmh), maxKmh)
        let t = (clamped - minKmh) / (maxKmh - minKmh)
        let curved = t.squareRoot()
        return minScrollPointsPerSecond + CGFloat(curved) * (maxScrollPointsPerSecond - minScrollPointsPerSecond)
    }

    static func obstacleInterval(forKmh kmh: Double) -> TimeInterval {
        let clamped = min(max(kmh, minKmh), maxKmh)
        let t = (clamped - minKmh) / (maxKmh - minKmh)
        return maxObstacleInterval - t * (maxObstacleInterval - minObstacleInterval)
    }
}
