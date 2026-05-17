# VoiceForge

**AVSpeechSynthesizer Demo — iOS Text-to-Speech Composition Studio**

VoiceForge is a production-quality iOS app demonstrating the full power of `AVSpeechSynthesizer` — Apple's built-in text-to-speech engine. Write text, choose from every available system voice, sculpt the sound with real-time effects, and watch each word light up as it's spoken.

---

## Features

### Compose Tab
- **Real-time word highlighting**: `AVSpeechSynthesizerDelegate.willSpeakRangeOfSpeechString(_:characterRange:utterance:)` drives a live `NSAttributedString` overlay — each word turns purple the instant it's voiced.
- **Pause / Resume / Stop**: Full playback control via `pauseSpeaking(at:)`, `continueSpeaking()`, and `stopSpeaking(at:)`.
- **Live progress bar**: Tracks `currentWordIndex` relative to `wordCount`.
- **Animated waveform**: 10-bar equalizer animation synced to `isSpeaking` state.
- **Export**: Shares composition text + voice settings as a `.txt` file via `UIActivityViewController`.
- **Save to Library**: Compositions are persisted to `UserDefaults` with JSON encoding.

### Voices Tab
- **Full voice catalog**: `AVSpeechSynthesisVoice.speechVoices()` returns every installed voice; grouped by language using `Locale.localizedString(forLanguageCode:)`.
- **Quality badges**: `AVSpeechSynthesisVoiceQuality` cases `.enhanced` and `.premium` surfaced as chips.
- **Live preview**: Tap any voice to hear it speak a sample sentence instantly.
- **Searchable**: Filter by name, language code, or language name.

### Effects Panel
- **Rate**: `AVSpeechUtterance.rate` — range 0.1–1.0 (system default is `AVSpeechUtteranceDefaultSpeechRate ≈ 0.5`)
- **Pitch**: `AVSpeechUtterance.pitchMultiplier` — range 0.5–2.0
- **Volume**: `AVSpeechUtterance.volume` — 0–100%
- **Silence padding**: `preUtteranceDelay` and `postUtteranceDelay` with 0.1s steps

### Library Tab
- Browse saved compositions
- Tap any to open a full player view with the same word-highlighting experience
- Swipe to delete

---

## Key AVSpeechSynthesizer APIs Demonstrated

| API | Usage |
|-----|-------|
| `AVSpeechSynthesizer` | Shared instance managing playback lifecycle |
| `AVSpeechUtterance(string:)` | Wraps text with voice + effect parameters |
| `AVSpeechSynthesisVoice(identifier:)` | Selects a specific installed voice |
| `AVSpeechSynthesisVoice.speechVoices()` | Enumerates all available system voices |
| `AVSpeechSynthesisVoiceQuality` | `.default` / `.enhanced` / `.premium` quality tiers |
| `AVSpeechSynthesisVoiceGender` | `.male` / `.female` / `.unspecified` |
| `AVSpeechSynthesizerDelegate` | `willSpeakRangeOfSpeechString` for word-level tracking |
| `AVSpeechUtteranceDefaultSpeechRate` | Baseline speech rate constant |
| `utterance.rate` | Playback speed control |
| `utterance.pitchMultiplier` | Pitch shift (0.5×–2.0×) |
| `utterance.volume` | Volume independent of system level |
| `utterance.preUtteranceDelay` | Silence before speaking begins |
| `utterance.postUtteranceDelay` | Silence after speaking ends |

---

## Apple Documentation

- [AVSpeechSynthesizer — Apple Developer Documentation](https://developer.apple.com/documentation/avfoundation/avspeechsynthesizer)
- [AVSpeechSynthesisVoice — Apple Developer Documentation](https://developer.apple.com/documentation/avfoundation/avspeechsynthesisvoice)
- [AVSpeechSynthesizerDelegate — Apple Developer Documentation](https://developer.apple.com/documentation/avfoundation/avspeechsynthesizerdelegate)
- [AVSpeechUtterance — Apple Developer Documentation](https://developer.apple.com/documentation/avfoundation/avspeechutterance)

---

## Architecture

Strict MVVM throughout:

```
VoiceForge/
├── Models/
│   ├── Composition.swift         — Codable value type, persisted via UserDefaults
│   └── VoiceProfile.swift        — Wraps AVSpeechSynthesisVoice with computed helpers
├── ViewModels/
│   ├── ComposeViewModel.swift    — AVSpeechSynthesizer owner + delegate, @MainActor
│   ├── VoicesViewModel.swift     — Voice catalog loader + preview synthesizer
│   └── LibraryViewModel.swift    — UserDefaults CRUD for [Composition]
└── Views/
    ├── MainTabView.swift
    ├── ComposeView.swift         — Text editor + highlighted playback display
    ├── HighlightedTextView.swift — UITextView wrapped via UIViewRepresentable
    ├── PlaybackControlsView.swift
    ├── WaveformBarView.swift     — 10-bar animated equalizer
    ├── EffectsSheet.swift        — Rate / pitch / volume / delay sliders
    ├── VoicePickerSheet.swift    — Searchable voice browser + live preview
    ├── VoicesView.swift          — Full voice catalog grouped by language
    └── LibraryView.swift         — Saved compositions + player detail
```

## Requirements

- iOS 16.2+
- Xcode 15+
- No third-party dependencies
