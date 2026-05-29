//
//  SpeechRecognitionService.swift
//  SoundML
//
//  Created by 백현진 on 5/27/26.
//

import AVFoundation
import Foundation
import Speech

@MainActor
final class SpeechRecognitionService {
    private let audioEngine = AVAudioEngine()
    private let recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var shouldReportRecognitionErrors = true
    private(set) var transcript: String?

    var onTranscript: ((String) -> Void)?
    var onError: ((Error) -> Void)?

    // speech의 추론을 위한 contextualStrings
    private let contextualStrings: [String] = []

    init(locale: Locale = Locale(identifier: "ko-KR")) {
        self.recognizer = SFSpeechRecognizer(locale: locale)
    }

    @MainActor
    var isRecording: Bool {
        audioEngine.isRunning
    }

    // Speech, 마이크 권한 요청
    func requestAuthorization() async throws {
        let speechAuthStatus = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }

        guard speechAuthStatus == .authorized else {
            throw SpeechRecognitionError.speechPermissionDenied
        }

        let audioAuthStatus = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { status in
                continuation.resume(returning: status)
            }
        }

        guard audioAuthStatus else {
            throw SpeechRecognitionError.microphonePermissionDenied
        }
    }

    func startRecognition() async throws {
        guard !audioEngine.isRunning else {
            throw SpeechRecognitionError.recognitionAlreadyRunning
        }

        try await requestAuthorization()

        guard let recognizer, recognizer.isAvailable else {
            throw SpeechRecognitionError.speechRecognizerUnavailable
        }
        shouldReportRecognitionErrors = true
        transcript = nil

        let recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest.contextualStrings = contextualStrings
        self.request = recognitionRequest

        let audioSession = AVAudioSession.sharedInstance()
        // record: 녹음 전용, measurement: 고품질 오디오 캡처, duckOthers: 앱 활성화 시 다른 오디오 볼륨 줄임
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        // 오디오 세션 활성화, notifyOthersOnDeactivation: 음성 인식 후, 다른 앱에서 소리 키움
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        // STT 실시간 반환
        recognitionRequest.shouldReportPartialResults = true
        // 자동으로 구두점 텍스트 추가
        recognitionRequest.addsPunctuation = true

        // inputNode를 통해 마이크 입력 들고옴
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        // 오디오 데이터 buffer 단위로 캡처,
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }

        self.audioEngine.prepare()
        do {
            try self.audioEngine.start()
        } catch {
            cleanupRecognition(cancelTask: true, reportCleanupError: false)
            throw error
        }
        
        self.recognitionTask = recognizer.recognitionTask(with: recognitionRequest) {
            [weak self] result, error in
            guard let self else { return }

            if let error {
                Task { @MainActor in
                    guard self.shouldReportRecognitionErrors else { return }
                    self.onError?(error)
                    self.cleanupRecognition(cancelTask: false, reportCleanupError: true)
                }
                return
            }

            if let result {
                let transcription = result.bestTranscription.formattedString
                Task { @MainActor in
                    self.transcript = transcription
                    self.onTranscript?(transcription)
                }
            }
        }
    }

    func stopRecognition() {
        shouldReportRecognitionErrors = false
        cleanupRecognition(cancelTask: true, reportCleanupError: true)
    }

    private func cleanupRecognition(cancelTask: Bool, reportCleanupError: Bool) {
        audioEngine.stop()
        if request != nil {
            audioEngine.inputNode.removeTap(onBus: 0)
        }

        if cancelTask {
            recognitionTask?.cancel()
        }
        recognitionTask = nil

        request?.endAudio()
        request = nil

        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            if reportCleanupError {
                onError?(error)
            }
        }
    }
}
