# EkiDash (駅ダッシュ)

Turn every train ride into a race. EkiDash is an iOS game you play *while
riding a train in Japan*: pick your boarding and destination station, and
the train's real GPS speed drives an endless-runner mini-game — faster
train, faster/harder game — while the ride's actual duration is the length
of the round. Arrive at your stop and your score posts to a leaderboard
scoped to that exact station pair (e.g. "Tokyo → Shinagawa"), so every
JR/Metro/Shinkansen segment has its own ranking.

## Why this idea

- **Speed as difficulty**: live CoreLocation speed feeds directly into the
  game's scroll speed and obstacle frequency (`GameConfig.swift`), so a
  Yamanote local and a 285 km/h Tokaido Shinkansen feel completely
  different to play.
- **Time as the round length**: there's no artificial timer — the round
  *is* the ride. A 3-minute hop and a 90-minute Shinkansen leg are both
  valid, self-contained sessions.
- **Perfect Stop**: when the train visibly decelerates into any station,
  a timing challenge arms itself; nailing the tap while the train is
  stopped scores a bonus, gamifying the actual physical sensation of
  arriving.
- **Per-route leaderboards**: every station-to-station pair is a distinct
  leaderboard (`RouteID` = origin + destination), crowd-sourcing "who's
  the fastest/best player on this exact segment" across all of Japan's
  rail network.
- **Works when GPS doesn't**: Japan's subways lose GPS fix underground
  constantly. `LocationSpeedManager` detects staleness and falls back to a
  synthetic speed curve so the game — and the ride — never just freezes,
  and a manual "We've Arrived" button always lets the player end the round.

## Architecture

```
Sources/
  App/            App entry point (EkiDashApp)
  Models/         Station, TrainRoute, ScoreEntry
  Data/           StationDatabase — curated real stations (Yamanote,
                  Tokaido Shinkansen, Osaka Loop) with coordinates
  Services/
    LocationSpeedManager   CoreLocation speed feed + geofenced
                           departure/arrival detection
    RideManager            Ride state machine (select → riding → arrived),
                           elapsed clock, score handoff
    LeaderboardService     CloudKit public-database leaderboard, queried
                           and sorted per routeID
    LocalScoreCache        UserDefaults fallback when CloudKit/network
                           is unreachable (common underground)
  Game/
    RailRunnerScene        SpriteKit endless runner; speed-driven scroll/
                           obstacle pacing + Perfect Stop challenge
    GameConfig              Tunable difficulty curve constants
  Views/          SwiftUI: route selection, live ride + HUD, results,
                  per-route and browsable leaderboards
```

Score, GPS speed, and CloudKit access all flow one-directionally into
`RideManager`, which is the single `@EnvironmentObject` the views observe —
`RailRunnerScene` never touches CloudKit or CoreLocation directly, it just
reads a `speedProvider` closure and reports score/events back out.

## Building the Xcode project

This repo ships Swift sources plus an [XcodeGen](https://github.com/yonaskolb/XcodeGen)
spec (`project.yml`) instead of a checked-in `.xcodeproj`, so the project
file itself never rots or produces noisy diffs. On a Mac:

```sh
brew install xcodegen
cd EkiDash
xcodegen generate
open EkiDash.xcodeproj
```

Then in Xcode:

1. **Signing & Capabilities** → set your Team, confirm the bundle ID
   (`com.ekidash.app` by default — change it and the iCloud container ID
   in `project.yml` if that's taken).
2. **iCloud capability** should already be enabled with a CloudKit
   container (`iCloud.com.ekidash.app`) via the generated entitlements.
   On first run, open the [CloudKit Dashboard](https://icloud.developer.apple.com/)
   for that container and mark `routeID` as **Queryable** and `score` as
   **Queryable + Sortable** on the auto-created `RouteScore` record type
   (CloudKit requires indexes for fields used in predicates/sorts before
   you deploy the schema to Production).
3. Run on a **physical device** — the Simulator doesn't report real GPS
   speed, so `LocationSpeedManager` will mostly exercise its simulated
   fallback curve. For a quick desk test, use Xcode's
   Debug → Simulate Location → a GPX route with varying speed.

## Known limitations / next steps

- `StationDatabase` coordinates are approximate (a few tens of meters) —
  fine for the 150m arrival geofence, not survey-grade. Swap in an
  authoritative dataset (e.g. an ekidata.jp export) before shipping, and
  expand well beyond the ~40 stations included here.
- Player identity is a local display name (`RideManager.playerName`); add
  Sign in with Apple or Game Center if you want portable identity/anti-cheat
  across devices.
- There's no server-side validation that a submitted score's `rideDurationSeconds`
  is physically plausible for its route — worth adding before treating the
  leaderboard as competitive/public.
