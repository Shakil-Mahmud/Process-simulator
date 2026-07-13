import SwiftUI

@main
struct EkiDashApp: App {
    @StateObject private var rideManager = RideManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(rideManager)
                .preferredColorScheme(.dark)
        }
    }
}
