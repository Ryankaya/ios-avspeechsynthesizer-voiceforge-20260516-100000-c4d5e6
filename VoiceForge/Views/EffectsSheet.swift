import SwiftUI
import AVFoundation

struct EffectsSheet: View {
    @Binding var composition: Composition
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Speed")
                            Spacer()
                            Text(rateDescription(composition.rate))
                                .foregroundColor(.purple)
                                .fontWeight(.medium)
                        }
                        Slider(value: $composition.rate, in: 0.1...1.0, step: 0.025)
                            .tint(.purple)
                        HStack {
                            Text("Slowest").font(.caption2).foregroundColor(.secondary)
                            Spacer()
                            Text("Fastest").font(.caption2).foregroundColor(.secondary)
                        }
                    }
                } header: { Text("Playback Rate") }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Pitch")
                            Spacer()
                            Text(String(format: "×%.2f", composition.pitch))
                                .foregroundColor(.purple)
                                .fontWeight(.medium)
                        }
                        Slider(value: $composition.pitch, in: 0.5...2.0, step: 0.05)
                            .tint(.purple)
                        HStack {
                            Text("Lower").font(.caption2).foregroundColor(.secondary)
                            Spacer()
                            Text("Higher").font(.caption2).foregroundColor(.secondary)
                        }
                    }
                } header: { Text("Pitch Multiplier") }

                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Volume")
                            Spacer()
                            Text("\(Int(composition.volume * 100))%")
                                .foregroundColor(.purple)
                                .fontWeight(.medium)
                        }
                        Slider(value: $composition.volume, in: 0.0...1.0, step: 0.05)
                            .tint(.purple)
                    }
                } header: { Text("Volume") }

                Section {
                    HStack {
                        Text("Before speaking")
                        Spacer()
                        Stepper(
                            "\(String(format: "%.1f", composition.preUtteranceDelay))s",
                            value: $composition.preUtteranceDelay,
                            in: 0.0...3.0,
                            step: 0.1
                        )
                    }
                    HStack {
                        Text("After speaking")
                        Spacer()
                        Stepper(
                            "\(String(format: "%.1f", composition.postUtteranceDelay))s",
                            value: $composition.postUtteranceDelay,
                            in: 0.0...3.0,
                            step: 0.1
                        )
                    }
                } header: { Text("Silence Padding") }

                Section {
                    Button("Reset to Defaults", role: .destructive) {
                        composition.rate = AVSpeechUtteranceDefaultSpeechRate
                        composition.pitch = 1.0
                        composition.volume = 1.0
                        composition.preUtteranceDelay = 0.0
                        composition.postUtteranceDelay = 0.0
                    }
                }
            }
            .navigationTitle("Voice Effects")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
        }
    }

    private func rateDescription(_ rate: Float) -> String {
        switch rate {
        case 0.0..<0.25: return "Very Slow"
        case 0.25..<0.42: return "Slow"
        case 0.42..<0.58: return "Normal"
        case 0.58..<0.75: return "Fast"
        default: return "Very Fast"
        }
    }
}
