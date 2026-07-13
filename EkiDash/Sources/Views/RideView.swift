import SpriteKit
import SwiftUI

struct RideView: View {
    @EnvironmentObject private var rideManager: RideManager
    @State private var scene: RailRunnerScene?

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                if let scene {
                    SpriteView(scene: scene)
                        .ignoresSafeArea()
                        .onTapGesture { scene.handleTap() }
                } else {
                    Color.clear.onAppear { scene = makeScene(size: geometry.size) }
                }

                RideHUDView()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private func makeScene(size: CGSize) -> RailRunnerScene {
        let scene = RailRunnerScene(size: size)
        scene.scaleMode = .resizeFill
        scene.speedProvider = { rideManager.currentSpeedKmh }
        scene.onScoreChange = { score in
            Task { @MainActor in rideManager.recordGameScore(score) }
        }
        scene.onPerfectStop = {
            Task { @MainActor in rideManager.recordPerfectStop() }
        }
        return scene
    }
}
