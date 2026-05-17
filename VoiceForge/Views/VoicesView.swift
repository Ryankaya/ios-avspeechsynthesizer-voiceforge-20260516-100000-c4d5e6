import SwiftUI

struct VoicesView: View {
    @ObservedObject var viewModel: VoicesViewModel

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.groups.isEmpty {
                    emptyState
                } else {
                    voiceList
                }
            }
            .navigationTitle("Voices")
        }
    }

    private var voiceList: some View {
        List {
            ForEach(viewModel.filteredGroups) { group in
                Section {
                    ForEach(group.voices) { voice in
                        VoiceRow(
                            voice: voice,
                            isPreviewing: viewModel.previewingVoiceId == voice.id,
                            onPreview: { viewModel.preview(voice) },
                            onStop: { viewModel.stopPreview() }
                        )
                    }
                } header: {
                    HStack(spacing: 6) {
                        Text(group.flag)
                        Text(group.languageName).fontWeight(.semibold)
                        Spacer()
                        Text("\(group.voices.count)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .searchable(text: $viewModel.searchText, prompt: "Search voices or languages")
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.wave.2.fill")
                .font(.system(size: 52))
                .foregroundColor(.purple.opacity(0.5))
            Text("No Voices Found")
                .font(.headline)
            Text("Install additional voices in Settings → Accessibility → Spoken Content → Voices.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

private struct VoiceRow: View {
    let voice: VoiceProfile
    let isPreviewing: Bool
    let onPreview: () -> Void
    let onStop: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(voice.name)
                        .font(.body)
                        .fontWeight(.medium)
                    if let badge = voice.qualityBadge {
                        Text(badge)
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.purple.opacity(0.12))
                            .foregroundColor(.purple)
                            .clipShape(Capsule())
                    }
                }
                Text(voice.language)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button {
                if isPreviewing { onStop() } else { onPreview() }
            } label: {
                Image(systemName: isPreviewing ? "speaker.wave.3.fill" : "play.circle.fill")
                    .font(.title2)
                    .foregroundColor(isPreviewing ? .purple : .secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 3)
    }
}
