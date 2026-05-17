import SwiftUI

struct WaveformBarView: View {
    let isActive: Bool
    private let barHeights: [CGFloat] = [10, 22, 36, 26, 14, 32, 18, 28, 12, 24]

    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(barHeights.enumerated()), id: \.offset) { index, height in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.purple.opacity(isActive ? 1.0 : 0.25))
                    .frame(width: 4, height: isActive ? height : 6)
                    .animation(
                        isActive
                            ? .easeInOut(duration: Double.random(in: 0.3...0.6))
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.06)
                            : .easeOut(duration: 0.3),
                        value: isActive
                    )
            }
        }
        .frame(height: 40)
    }
}
