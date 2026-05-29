//
//  SpeechViewModel.swift
//  SoundML
//
//  Created by 백현진 on 5/29/26.
//

import Combine
import Foundation

@MainActor
final class SpeechViewModel: ObservableObject {
    @Published private(set) var transcript = ""
    @Published private(set) var isRecording = false
    @Published var errorMessage: String?

    private let speechRecognitionService: SpeechRecognitionService

    init(speechRecognitionService: SpeechRecognitionService) {
        self.speechRecognitionService = speechRecognitionService
        bindSpeechRecognitionService()
    }
    
    convenience init() {
        self.init(speechRecognitionService: SpeechRecognitionService())
    }
    
//MARK: - STT
    func startRecognition() {
        Task {
            do {
                try await speechRecognitionService.startRecognition()
                isRecording = speechRecognitionService.isRecording
                errorMessage = nil
            } catch {
                handleError(error)
            }
        }
    }

    func stopRecognition() {
        speechRecognitionService.stopRecognition()
        isRecording = speechRecognitionService.isRecording
    }

    func toggleRecognition() {
        if isRecording {
            stopRecognition()
        } else {
            startRecognition()
        }
    }

    private func bindSpeechRecognitionService() {
        speechRecognitionService.onTranscript = { [weak self] transcript in
            Task { @MainActor in
                self?.transcript = transcript
            }
        }

        speechRecognitionService.onError = { [weak self] error in
            Task { @MainActor in
                self?.handleError(error)
            }
        }
    }

    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
        isRecording = speechRecognitionService.isRecording
    }
}
