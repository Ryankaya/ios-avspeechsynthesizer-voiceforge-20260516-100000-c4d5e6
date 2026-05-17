import Foundation
import AVFoundation
import Combine

@MainActor
final class ComposeViewModel: NSObject, ObservableObject {

    // MARK: - Published
    @Published var composition: Composition
    @Published var isSpeaking: Bool = false
    @Published var isPaused: Bool = false
    @Published var highlightedRange: NSRange? = nil
    @Published var currentWordIndex: Int = 0
    @Published var wordCount: Int = 0
    @Published var shareItem: ShareableText? = nil

    // MARK: - Private
    private let synthesizer = AVSpeechSynthesizer()

    struct ShareableText: Identifiable {
        let id = UUID()
        let url: URL
    }

    init(composition: Composition = .makeDefault()) {
        self.composition = composition
        super.init()
        synthesizer.delegate = self
        refreshWordCount()
    }

    var progressFraction: Double {
        guard wordCount > 0 else { return 0 }
        return Double(currentWordIndex) / Double(wordCount)
    }

    func refreshWordCount() {
        wordCount = composition.text
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .count
    }

    func play() {
        guard !composition.text.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        if isPaused {
            synthesizer.continueSpeaking()
            return
        }

        let utterance = buildUtterance()
        currentWordIndex = 0
        highlightedRange = nil
        synthesizer.speak(utterance)
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .word)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    func exportAsText() {
        let header = "# \(composition.title)\n\nVoice: \(composition.voiceName) (\(composition.languageCode))\nRate: \(String(format: "%.2f", composition.rate))  Pitch: \(String(format: "%.2f", composition.pitch))  Volume: \(String(format: "%.0f%%", composition.volume * 100))\n\n---\n\n"
        let content = header + composition.text
        let tmpURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(composition.title.replacingOccurrences(of: " ", with: "_"))
            .appendingPathExtension("txt")
        try? content.write(to: tmpURL, atomically: true, encoding: .utf8)
        shareItem = ShareableText(url: tmpURL)
    }

    private func buildUtterance() -> AVSpeechUtterance {
        let utterance = AVSpeechUtterance(string: composition.text)
        utterance.voice = AVSpeechSynthesisVoice(identifier: composition.voiceIdentifier)
        utterance.rate = composition.rate
        utterance.pitchMultiplier = composition.pitch
        utterance.volume = composition.volume
        utterance.preUtteranceDelay = composition.preUtteranceDelay
        utterance.postUtteranceDelay = composition.postUtteranceDelay
        return utterance
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension ComposeViewModel: AVSpeechSynthesizerDelegate {

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in
            isSpeaking = true
            isPaused = false
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in
            isSpeaking = false
            isPaused = false
            currentWordIndex = 0
            highlightedRange = nil
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) {
        Task { @MainActor in
            isPaused = true
            isSpeaking = false
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) {
        Task { @MainActor in
            isPaused = false
            isSpeaking = true
        }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in
            isSpeaking = false
            isPaused = false
            currentWordIndex = 0
            highlightedRange = nil
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        willSpeakRangeOfSpeechString characterRange: NSRange,
        utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            highlightedRange = characterRange
            let prefix = (utterance.speechString as NSString).substring(to: characterRange.location)
            let wordsSpoken = prefix
                .components(separatedBy: .whitespacesAndNewlines)
                .filter { !$0.isEmpty }
                .count
            currentWordIndex = max(0, wordsSpoken)
        }
    }
}
