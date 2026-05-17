import SwiftUI

struct ComposeView: View {
    @StateObject private var vm: ComposeViewModel
    @ObservedObject var libraryVM: LibraryViewModel
    @State private var showEffects = false
    @State private var showVoicePicker = false
    @State private var showSaveAlert = false
    @State private var saveTitle = ""

    init(libraryVM: LibraryViewModel) {
        _vm = StateObject(wrappedValue: ComposeViewModel())
        self.libraryVM = libraryVM
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                highlightPanel
                Divider()
                editorPanel
                Divider()
                voiceInfoBar
                if vm.isSpeaking || vm.isPaused {
                    progressRow
                }
                controlsPanel
                statsRow
            }
            .navigationTitle("VoiceForge")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { toolbarItems }
            .sheet(isPresented: $showEffects) {
                EffectsSheet(composition: $vm.composition)
            }
            .sheet(isPresented: $showVoicePicker) {
                VoicePickerSheet(selectedId: $vm.composition.voiceIdentifier)
            }
            .sheet(item: $vm.shareItem) { item in
                ActivitySheet(url: item.url)
            }
            .alert("Save Composition", isPresented: $showSaveAlert) {
                TextField("Title", text: $saveTitle)
                Button("Save") {
                    vm.composition.title = saveTitle
                    vm.composition.createdAt = Date()
                    libraryVM.save(vm.composition)
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Name this composition for your library.")
            }
        }
    }

    private var highlightPanel: some View {
        HighlightedTextView(text: vm.composition.text, highlightedRange: vm.highlightedRange)
            .frame(maxWidth: .infinity)
            .frame(height: 200)
            .background(Color(.systemGroupedBackground))
    }

    private var editorPanel: some View {
        TextEditor(text: $vm.composition.text)
            .frame(maxWidth: .infinity)
            .frame(height: 140)
            .padding(.horizontal, 4)
            .disabled(vm.isSpeaking)
            .onChange(of: vm.composition.text) { _ in
                vm.refreshWordCount()
            }
    }

    private var voiceInfoBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "waveform.circle.fill")
                .foregroundColor(.purple)
                .font(.title3)
            VStack(alignment: .leading, spacing: 1) {
                Text(vm.composition.voiceName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(vm.composition.languageCode)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button("Change Voice") { showVoicePicker = true }
                .font(.subheadline)
                .foregroundColor(.purple)
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
    }

    private var progressRow: some View {
        VStack(spacing: 4) {
            ProgressView(value: vm.progressFraction)
                .tint(.purple)
                .padding(.horizontal)
            Text("Word \(vm.currentWordIndex) of \(vm.wordCount)")
                .font(.caption2)
                .foregroundColor(.purple)
        }
        .padding(.bottom, 4)
    }

    private var controlsPanel: some View {
        PlaybackControlsView(viewModel: vm)
            .padding(.vertical, 16)
    }

    private var statsRow: some View {
        HStack {
            Label("\(vm.wordCount) words", systemImage: "text.word.spacing")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Label(vm.composition.voiceName, systemImage: "waveform")
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal)
        .padding(.bottom, 12)
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button {
                showEffects = true
            } label: {
                Image(systemName: "slider.horizontal.3")
            }
        }
        ToolbarItemGroup(placement: .navigationBarTrailing) {
            Button {
                vm.exportAsText()
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .disabled(vm.isSpeaking)

            Button {
                saveTitle = vm.composition.title
                showSaveAlert = true
            } label: {
                Image(systemName: "square.and.arrow.down")
            }
            .disabled(vm.isSpeaking)
        }
    }
}

private struct ActivitySheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
