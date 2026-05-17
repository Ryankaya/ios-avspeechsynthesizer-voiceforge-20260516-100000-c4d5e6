import SwiftUI

struct LibraryView: View {
    @ObservedObject var viewModel: LibraryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.compositions.isEmpty {
                    emptyState
                } else {
                    compositionList
                }
            }
            .navigationTitle("Library")
        }
    }

    private var compositionList: some View {
        List {
            ForEach(viewModel.compositions) { composition in
                NavigationLink(value: composition) {
                    CompositionRow(composition: composition)
                }
            }
            .onDelete(perform: viewModel.delete)
        }
        .navigationDestination(for: Composition.self) { composition in
            CompositionPlayerView(composition: composition)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "books.vertical")
                .font(.system(size: 52))
                .foregroundColor(.purple.opacity(0.4))
            Text("No Saved Compositions")
                .font(.headline)
            Text("Save compositions from the Compose tab using the save button.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

private struct CompositionRow: View {
    let composition: Composition

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(composition.title)
                .font(.headline)
            Text(composition.text)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            HStack {
                Label(composition.voiceName, systemImage: "waveform")
                    .font(.caption2)
                    .foregroundColor(.purple)
                Spacer()
                Text(composition.createdAt, format: .dateTime.month(.abbreviated).day().hour().minute())
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 3)
    }
}

struct CompositionPlayerView: View {
    let composition: Composition
    @StateObject private var vm: ComposeViewModel

    init(composition: Composition) {
        self.composition = composition
        _vm = StateObject(wrappedValue: ComposeViewModel(composition: composition))
    }

    var body: some View {
        VStack(spacing: 20) {
            HighlightedTextView(text: vm.composition.text, highlightedRange: vm.highlightedRange)
                .frame(maxWidth: .infinity)
                .frame(height: 280)
                .background(Color(.systemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal)

            VStack(spacing: 6) {
                Label(vm.composition.voiceName, systemImage: "waveform.circle.fill")
                    .foregroundColor(.purple)
                    .fontWeight(.medium)
                HStack(spacing: 20) {
                    InfoChip(icon: "speedometer", text: rateLabel(vm.composition.rate))
                    InfoChip(icon: "music.note", text: String(format: "×%.2f pitch", vm.composition.pitch))
                    InfoChip(icon: "speaker.wave.2", text: "\(Int(vm.composition.volume * 100))%")
                }
            }

            if vm.isSpeaking || vm.isPaused {
                ProgressView(value: vm.progressFraction)
                    .tint(.purple)
                    .padding(.horizontal)
                Text("Word \(vm.currentWordIndex) of \(vm.wordCount)")
                    .font(.caption)
                    .foregroundColor(.purple)
            }

            PlaybackControlsView(viewModel: vm)
            Spacer()
        }
        .padding(.top, 8)
        .navigationTitle(composition.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func rateLabel(_ rate: Float) -> String {
        switch rate {
        case 0.0..<0.42: return "Slow"
        case 0.42..<0.58: return "Normal"
        default: return "Fast"
        }
    }
}

private struct InfoChip: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption2)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(Capsule())
        .foregroundColor(.secondary)
    }
}
