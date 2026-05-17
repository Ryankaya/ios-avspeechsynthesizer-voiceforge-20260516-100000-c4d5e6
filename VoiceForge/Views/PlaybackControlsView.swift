import SwiftUI

struct PlaybackControlsView: View {
    @ObservedObject var viewModel: ComposeViewModel

    var body: some View {
        HStack(spacing: 44) {
            Button {
                viewModel.stop()
            } label: {
                Image(systemName: "stop.fill")
                    .font(.system(size: 22))
                    .foregroundColor(viewModel.isSpeaking || viewModel.isPaused ? .primary : Color.primary.opacity(0.25))
            }
            .disabled(!viewModel.isSpeaking && !viewModel.isPaused)

            Button {
                if viewModel.isSpeaking {
                    viewModel.pause()
                } else {
                    viewModel.play()
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.purple)
                        .frame(width: 72, height: 72)
                        .shadow(color: .purple.opacity(0.4), radius: viewModel.isSpeaking ? 16 : 4)

                    Image(systemName: viewModel.isSpeaking ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                        .offset(x: viewModel.isSpeaking ? 0 : 2)
                }
            }
            .animation(.easeInOut(duration: 0.15), value: viewModel.isSpeaking)

            WaveformBarView(isActive: viewModel.isSpeaking)
                .frame(width: 52)
        }
    }
}
