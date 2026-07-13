import SwiftUI

struct RideHUDView: View {
    @EnvironmentObject private var rideManager: RideManager

    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    if let route = rideManager.route {
                        Text(route.displayName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                    }
                    Text(elapsedLabel)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white.opacity(0.8))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Label("\(Int(rideManager.currentSpeedKmh.rounded())) km/h", systemImage: gpsIcon)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.white)
                    if !rideManager.isGpsAvailable {
                        Text("Estimating speed (no GPS)")
                            .font(.caption2)
                            .foregroundStyle(Theme.accent)
                    }
                }
            }
            .padding(12)
            .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 14))
            .padding(.horizontal)
            .padding(.top, 8)

            Spacer()

            Button {
                rideManager.finishRide(auto: false)
            } label: {
                Text("We've Arrived")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(.black.opacity(0.45))
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            .padding(.bottom, 24)
        }
    }

    private var gpsIcon: String {
        rideManager.isGpsAvailable ? "location.fill" : "location.slash"
    }

    private var elapsedLabel: String {
        let total = Int(rideManager.elapsedSeconds)
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
