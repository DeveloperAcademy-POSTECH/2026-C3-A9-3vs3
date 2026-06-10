//
//  DefinitionView.swift
//  SoundML
//
//  Created by 하진엽 on 6/5/26.
//

import AVFoundation
import SwiftUI

struct DefinitionView: View {
    
    let data: PangyoTerm
    @State private var speechSynthesizer = AVSpeechSynthesizer()
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 36) {
                VStack(alignment: .leading, spacing: 24) {
                    BackBar()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center, spacing: 16) {
                            Text(data.term)
                                .pretendard(.semibold, size: 36)
                                .frame(height: 48)
                                .foregroundStyle(.black)
                            
                            TTSButton {
                                speakTerm()
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(data.engTerm)
                            .pretendard(.medium, size: 20)
                            .frame(height: 28)
                            .foregroundStyle(Color("Gray#1"))
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(Array(data.definitions.enumerated()), id: \.offset) { index, definition in
                            Definition(index: index + 1, definition: definition)
                        }
                    }
                    .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Example(example: data.example)
                    .padding(.horizontal, 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
        .enableSwipeBack()
    }

    private func speakTerm() {
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }

        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            #if DEBUG
            print("[DefinitionView] Failed to configure audio session for TTS: \(error.localizedDescription)")
            #endif
        }

        let utterance = AVSpeechUtterance(string: data.term)
        utterance.voice = AVSpeechSynthesisVoice(language: "ko-KR")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate
        utterance.pitchMultiplier = 1.0

        speechSynthesizer.speak(utterance)
    }
}

#Preview {
    DefinitionView(data: PangyoTerm(
        id: 1,
        term: "씨레벨",
        engTerm: "C-Level",
        definitions: [
            "기업의 최고 경영진",
            "전략적인 의사결정을 내리고 기업의 방향성을 정하는 중요한 역할"
        ],
        example: "이번 의사결정은 씨레벨에서 컨펌이 필요합니다."
    ))
}

private struct SwipeBackGestureEnabler: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        DispatchQueue.main.async {
            guard let navigationController = uiViewController.navigationController else {
                return
            }

            navigationController.interactivePopGestureRecognizer?.isEnabled = true
            navigationController.interactivePopGestureRecognizer?.delegate = nil
        }
    }
}

private extension View {
    func enableSwipeBack() -> some View {
        background(SwipeBackGestureEnabler())
    }
}
