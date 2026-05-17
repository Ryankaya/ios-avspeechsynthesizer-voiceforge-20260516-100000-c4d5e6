import SwiftUI
import AVFoundation

struct VoicePickerSheet: View {
    @Binding var selectedId: String
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = VoicesViewModel()

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.filteredGroups) { group in
                    Section {
                        ForEach(group.voices) { voice in
                            VoicePickerRow(
                                voice: voice,
                                isSelected: selectedId == voice.id,
                                isPreviewing: vm.previewingVoiceId == voice.id
                            ) {
                                vm.preview(voice)
                                selectedId = voice.id
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                    dismiss()
                                }
                            }
                        }
                    } header: {
                        HStack(spacing: 6) {
                            Text(group.flag)
                            Text(group.languageName).fontWeight(.semibold)
                        }
                    }
                }
            }
            .searchable(text: $vm.searchText, prompt: "Search voices or languages")
            .navigationTitle("Select Voice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

private struct VoicePickerRow: View {
    let voice: VoiceProfile
    let isSelected: Bool
    let isPreviewing: Bool
    let onTap: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(voice.name)
                        .fontWeight(isSelected ? .semibold : .regular)
                    if let badge = voice.qualityBadge {
                        Text(badge)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.purple.opacity(0.15))
                            .foregroundColor(.purple)
                            .clipShape(Capsule())
                    }
                }
                Text(voice.language)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if isPreviewing {
                Image(systemName: "speaker.wave.3.fill")
                    .foregroundColor(.purple)
                    .font(.title3)
            } else if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.purple)
                    .font(.title3)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
        .padding(.vertical, 2)
    }
}
