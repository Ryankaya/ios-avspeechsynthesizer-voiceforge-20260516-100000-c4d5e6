import Foundation
import AVFoundation

struct Composition: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var text: String
    var voiceIdentifier: String
    var rate: Float
    var pitch: Float
    var volume: Float
    var preUtteranceDelay: TimeInterval
    var postUtteranceDelay: TimeInterval
    var createdAt: Date

    var voiceName: String {
        AVSpeechSynthesisVoice(identifier: voiceIdentifier)?.name ?? "System Default"
    }

    var languageCode: String {
        AVSpeechSynthesisVoice(identifier: voiceIdentifier)?.language ?? "en-US"
    }

    static func == (lhs: Composition, rhs: Composition) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }

    static func makeDefault() -> Composition {
        let defaultVoiceId = AVSpeechSynthesisVoice(language: "en-US")?.identifier ?? ""
        return Composition(
            title: "My First Composition",
            text: "Welcome to VoiceForge — your personal text-to-speech studio. Edit this text and tap play to hear it come to life with real-time word highlighting.",
            voiceIdentifier: defaultVoiceId,
            rate: AVSpeechUtteranceDefaultSpeechRate,
            pitch: 1.0,
            volume: 1.0,
            preUtteranceDelay: 0.0,
            postUtteranceDelay: 0.0,
            createdAt: Date()
        )
    }
}
