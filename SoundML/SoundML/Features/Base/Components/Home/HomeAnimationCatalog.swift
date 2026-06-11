//
//  HomeAnimationCatalog.swift
//  SoundML
//
//  Created by 백현진 on 6/10/26.
//

@preconcurrency import AVFoundation
import CoreGraphics
import Foundation

enum HomeAnimationCatalog {
    struct VoiceProfile {
        let voiceIdentifier: String
        let rate: Float
        let pitchMultiplier: Float
        let volume: Float

        var voice: AVSpeechSynthesisVoice? {
            AVSpeechSynthesisVoice.speechVoices()
                .first { $0.identifier == voiceIdentifier }
            ?? AVSpeechSynthesisVoice(language: "ko-KR")
        }
    }

    static let names = [
        "homeCharacter1",
        "homeCharacter2",
        "homeCharacter3",
        "homeCharacter4"
    ]

    static func randomName(excluding currentName: String? = nil) -> String {
        let candidates = names.filter { $0 != currentName }
        return candidates.randomElement() ?? names[0]
    }

    static func scale(for resourceName: String) -> CGFloat {
        switch resourceName {
        case "homeCharacter2", "homeCharacter4":
            return 1.2
        default:
            return 1
        }
    }

    static func voiceProfile(for resourceName: String) -> VoiceProfile {
        switch resourceName {
        case "homeCharacter1":
            return VoiceProfile(
                voiceIdentifier: "com.apple.eloquence.ko-KR.Grandpa",
                rate: 0.6,
                pitchMultiplier: 0.58,
                volume: 1
            )
        case "homeCharacter2":
            return VoiceProfile(
                voiceIdentifier: "com.apple.eloquence.ko-KR.Flo",
                rate: 0.6,
                pitchMultiplier: 1.12,
                volume: 1
            )
        case "homeCharacter3":
            return VoiceProfile(
                voiceIdentifier: "com.apple.eloquence.ko-KR.Reed",
                rate: 0.6,
                pitchMultiplier: 0.72,
                volume: 1
            )
        case "homeCharacter4":
            return VoiceProfile(
                voiceIdentifier: "com.apple.eloquence.ko-KR.Sandy",
                rate: 0.6,
                pitchMultiplier: 1.35,
                volume: 1
            )
        default:
            return VoiceProfile(
                voiceIdentifier: "com.apple.voice.super-compact.ko-KR.Yuna",
                rate: AVSpeechUtteranceDefaultSpeechRate,
                pitchMultiplier: 1,
                volume: 1
            )
        }
    }
}
