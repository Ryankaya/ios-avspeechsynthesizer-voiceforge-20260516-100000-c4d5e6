import Foundation
import AVFoundation

struct VoiceProfile: Identifiable {
    let id: String
    let name: String
    let language: String
    let quality: AVSpeechSynthesisVoiceQuality
    let gender: AVSpeechSynthesisVoiceGender

    var qualityBadge: String? {
        switch quality {
        case .enhanced: return "Enhanced"
        case .premium: return "Premium"
        default: return nil
        }
    }

    var genderIcon: String {
        switch gender {
        case .male: return "person.fill"
        case .female: return "person.fill"
        default: return "person.fill"
        }
    }

    var languageFlag: String {
        let base: UInt32 = 127397
        let code = language.prefix(2).uppercased()
        var flag = ""
        for scalar in code.unicodeScalars {
            if let flagScalar = Unicode.Scalar(base + scalar.value) {
                flag.append(Character(flagScalar))
            }
        }
        return flag.isEmpty ? "🌐" : flag
    }

    init(voice: AVSpeechSynthesisVoice) {
        id = voice.identifier
        name = voice.name
        language = voice.language
        quality = voice.quality
        gender = voice.gender
    }
}
