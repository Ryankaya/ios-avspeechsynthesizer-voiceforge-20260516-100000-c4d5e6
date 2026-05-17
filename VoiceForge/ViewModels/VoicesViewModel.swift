import Foundation
import AVFoundation

@MainActor
final class VoicesViewModel: ObservableObject {

    struct VoiceGroup: Identifiable {
        let id: String
        let languageName: String
        let flag: String
        let voices: [VoiceProfile]
    }

    @Published var groups: [VoiceGroup] = []
    @Published var searchText: String = ""
    @Published var previewingVoiceId: String? = nil

    private let previewSynthesizer = AVSpeechSynthesizer()

    init() {
        loadVoices()
    }

    var filteredGroups: [VoiceGroup] {
        guard !searchText.isEmpty else { return groups }
        return groups.compactMap { group in
            let matched = group.voices.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.language.localizedCaseInsensitiveContains(searchText) ||
                group.languageName.localizedCaseInsensitiveContains(searchText)
            }
            guard !matched.isEmpty else { return nil }
            return VoiceGroup(id: group.id, languageName: group.languageName, flag: group.flag, voices: matched)
        }
    }

    func preview(_ voice: VoiceProfile) {
        previewSynthesizer.stopSpeaking(at: .immediate)
        previewingVoiceId = voice.id

        let utterance = AVSpeechUtterance(string: "Hi, I'm \(voice.name). This is how I sound.")
        utterance.voice = AVSpeechSynthesisVoice(identifier: voice.id)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        previewSynthesizer.speak(utterance)

        Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            previewingVoiceId = nil
        }
    }

    func stopPreview() {
        previewSynthesizer.stopSpeaking(at: .immediate)
        previewingVoiceId = nil
    }

    private func loadVoices() {
        var map: [String: [VoiceProfile]] = [:]
        for voice in AVSpeechSynthesisVoice.speechVoices() {
            let profile = VoiceProfile(voice: voice)
            map[voice.language, default: []].append(profile)
        }

        groups = map.map { (lang, voices) in
            let langName = Locale.current.localizedString(forLanguageCode: lang) ?? lang
            let flag = languageFlag(for: lang)
            let sorted = voices.sorted { lhs, rhs in
                lhs.quality.rawValue > rhs.quality.rawValue
            }
            return VoiceGroup(id: lang, languageName: langName, flag: flag, voices: sorted)
        }
        .sorted { $0.languageName < $1.languageName }
    }

    private func languageFlag(for code: String) -> String {
        let base: UInt32 = 127397
        let langCode = code.prefix(2).uppercased()
        var flag = ""
        for scalar in langCode.unicodeScalars {
            if let flagScalar = Unicode.Scalar(base + scalar.value) {
                flag.append(Character(flagScalar))
            }
        }
        return flag.isEmpty ? "🌐" : flag
    }
}
