//
//  HomeCharacterSpeechController.swift
//  SoundML
//
//  Created by 백현진 on 6/10/26.
//

@preconcurrency import AVFoundation
import Combine
import Foundation

@MainActor
final class HomeCharacterSpeechController: NSObject, ObservableObject {
    @Published private(set) var isSpeaking = false

    private let synthesizer = AVSpeechSynthesizer()
    private var speechContinuation: CheckedContinuation<Void, Never>?
    private var isReplacingSpeech = false
    private var voiceCache: [String: AVSpeechSynthesisVoice] = [:]

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func prepare(for characterName: String) {
        configureAudioSession()
        _ = voice(for: characterName)
    }

    func speakSentence(
        _ sentence: String,
        for characterName: String
    ) async {
        if synthesizer.isSpeaking {
            isReplacingSpeech = true
            finishSpeaking(resetReplacingSpeech: false)
            synthesizer.stopSpeaking(at: .immediate)
        } else {
            finishSpeaking()
        }

        let text = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            return
        }

        configureAudioSession()

        let profile = HomeAnimationCatalog.voiceProfile(for: characterName)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice(for: characterName)
        utterance.rate = profile.rate
        utterance.pitchMultiplier = profile.pitchMultiplier
        utterance.volume = profile.volume
        utterance.preUtteranceDelay = 0
        utterance.postUtteranceDelay = 0

        #if DEBUG
        if let voice = utterance.voice {
            print("[HomeCharacterSpeechController] \(characterName) voice=\(voice.name), language=\(voice.language), gender=\(voice.gender.rawValue), pitch=\(profile.pitchMultiplier), rate=\(profile.rate)")
        } else {
            print("[HomeCharacterSpeechController] \(characterName) voice=nil, pitch=\(profile.pitchMultiplier), rate=\(profile.rate)")
        }
        #endif

        isSpeaking = true

        await withCheckedContinuation { continuation in
            speechContinuation = continuation
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        guard synthesizer.isSpeaking else {
            finishSpeaking()
            return
        }

        synthesizer.stopSpeaking(at: .immediate)
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            #if DEBUG
            print("[HomeCharacterSpeechController] Failed to configure audio session: \(error.localizedDescription)")
            #endif
        }
    }

    private func voice(for characterName: String) -> AVSpeechSynthesisVoice? {
        if let cachedVoice = voiceCache[characterName] {
            return cachedVoice
        }

        guard let voice = HomeAnimationCatalog.voiceProfile(for: characterName).voice else {
            return nil
        }

        voiceCache[characterName] = voice
        return voice
    }

    private func finishSpeaking(resetReplacingSpeech: Bool = true) {
        isSpeaking = false
        let speechContinuation = speechContinuation
        self.speechContinuation = nil
        if resetReplacingSpeech {
            isReplacingSpeech = false
        }
        speechContinuation?.resume()
    }
}

extension HomeCharacterSpeechController: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            finishSpeaking()
        }
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        Task { @MainActor in
            guard !isReplacingSpeech else {
                isReplacingSpeech = false
                return
            }

            finishSpeaking()
        }
    }
}
