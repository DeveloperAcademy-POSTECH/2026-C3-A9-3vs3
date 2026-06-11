//
//  SpeechRecognitionService.swift
//  SoundML
//
//  Created by 백현진 on 5/27/26.
//

import Foundation
import Speech

@MainActor
final class SpeechRecognitionService {
    private let locale: Locale
    private let contextualStrings: [String]
    private let authorizationHandler: SpeechAuthorizationHandler
    private let audioInputHandler: SpeechAudioInputHandler
    private let analyzerFactory: SpeechAnalyzerFactory

    private var analyzer: SpeechAnalyzer?
    private var speechTranscriber: SpeechTranscriber?
    private var dictationTranscriber: DictationTranscriber?
    private var analyzerTask: Task<Void, Never>?
    private var resultTask: Task<Void, Never>?
    private var shouldReportRecognitionErrors = true
    private var recognitionSessionID = UUID()

    private(set) var transcript: String?

    var onTranscript: ((String) -> Void)?
    var onError: ((Error) -> Void)?
    var onAudioLevel: (@MainActor @Sendable (Float) -> Void)?
    var onInputBufferOverflow: (@MainActor @Sendable () -> Void)?

    convenience init(locale: Locale = Locale(identifier: "ko-KR")) {
        self.init(
            locale: locale,
            contextualStrings: ProperNoun.contextualStrings,
            authorizationHandler: SpeechAuthorizationHandler(),
            audioInputHandler: SpeechAudioInputHandler(),
            analyzerFactory: SpeechAnalyzerFactory()
        )
    }

    init(
        locale: Locale,
        contextualStrings: [String],
        authorizationHandler: SpeechAuthorizationHandler,
        audioInputHandler: SpeechAudioInputHandler,
        analyzerFactory: SpeechAnalyzerFactory
    ) {
        self.locale = locale
        self.contextualStrings = contextualStrings
        self.authorizationHandler = authorizationHandler
        self.audioInputHandler = audioInputHandler
        self.analyzerFactory = analyzerFactory
    }

    var isRecording: Bool {
        audioInputHandler.isRecording
    }

    func requestAuthorization() async throws {
        try await authorizationHandler.requestAuthorization()
    }

    func startRecognition() async throws {
        guard !audioInputHandler.isRecording else {
            throw SpeechRecognitionError.recognitionAlreadyRunning
        }

        try await requestAuthorization()

        shouldReportRecognitionErrors = true
        let sessionID = UUID()
        recognitionSessionID = sessionID
        transcript = nil

        let configuration = try await analyzerFactory.makeConfiguration(locale: locale)
        speechTranscriber = configuration.speechTranscriber
        dictationTranscriber = configuration.dictationTranscriber

        do {
            let inputFormat = try audioInputHandler.activateSession()
            let analysisFormat = try await analyzerFactory.bestAvailableAudioFormat(
                compatibleWith: configuration.modules,
                considering: inputFormat
            )
            let analyzer = try await analyzerFactory.prepareAnalyzer(
                modules: configuration.modules,
                analysisFormat: analysisFormat,
                contextualStrings: contextualStrings
            )
            let inputSequence = try audioInputHandler.startInputStream(
                analysisFormat: analysisFormat,
                onAudioLevel: onAudioLevel,
                onBufferOverflow: onInputBufferOverflow
            )

            self.analyzer = analyzer

            startSelectedResultTask(sessionID: sessionID)
            startAnalyzerTask(analyzer: analyzer, inputSequence: inputSequence, sessionID: sessionID)
        } catch {
            await cleanupRecognition(cancelAnalyzer: true, reportCleanupError: false)
            throw error
        }
    }

    func stopRecognition() async {
        shouldReportRecognitionErrors = false
        await cleanupRecognition(cancelAnalyzer: true, reportCleanupError: true)
    }

    private func startSelectedResultTask(sessionID: UUID) {
        if let speechTranscriber {
            resultTask = SpeechResultHandler.makeResultTask(
                for: speechTranscriber,
                shouldAcceptResult: { [weak self] in
                    self?.shouldAcceptResult(sessionID: sessionID) ?? false
                },
                onTranscript: { [weak self] transcription in
                    self?.handleTranscript(transcription)
                },
                onError: { [weak self] error in
                    self?.handleRecognitionError(error)
                }
            )
            return
        }

        if let dictationTranscriber {
            resultTask = SpeechResultHandler.makeResultTask(
                for: dictationTranscriber,
                shouldAcceptResult: { [weak self] in
                    self?.shouldAcceptResult(sessionID: sessionID) ?? false
                },
                onTranscript: { [weak self] transcription in
                    self?.handleTranscript(transcription)
                },
                onError: { [weak self] error in
                    self?.handleRecognitionError(error)
                }
            )
        }
    }

    private func startAnalyzerTask(
        analyzer: SpeechAnalyzer,
        inputSequence: AsyncStream<AnalyzerInput>,
        sessionID: UUID
    ) {
        analyzerTask = Task { [weak self] in
            do {
                try await analyzer.start(inputSequence: inputSequence)
            } catch {
                await MainActor.run {
                    guard let self,
                          self.shouldAcceptResult(sessionID: sessionID) else {
                        return
                    }

                    self.handleRecognitionError(error)
                }
            }
        }
    }

    private func shouldAcceptResult(sessionID: UUID) -> Bool {
        shouldReportRecognitionErrors && recognitionSessionID == sessionID
    }

    private func handleTranscript(_ transcription: String) {
        transcript = transcription
        onTranscript?(transcription)
    }

    private func handleRecognitionError(_ error: Error) {
        onError?(error)
        Task {
            await cleanupRecognition(cancelAnalyzer: true, reportCleanupError: true)
        }
    }

    private func cleanupRecognition(cancelAnalyzer: Bool, reportCleanupError: Bool) async {
        audioInputHandler.cleanup(reportCleanupError: reportCleanupError, onError: onError)
        let currentAnalyzerTask = analyzerTask
        let currentResultTask = resultTask
        let currentAnalyzer = analyzer

        if cancelAnalyzer {
            currentAnalyzerTask?.cancel()
            currentResultTask?.cancel()
            await currentAnalyzer?.cancelAndFinishNow()
        } else {
            do {
                try await currentAnalyzer?.finalizeAndFinishThroughEndOfInput()
            } catch {
                if reportCleanupError {
                    onError?(error)
                }
            }
        }

        analyzerTask = nil
        resultTask = nil
        analyzer = nil
        speechTranscriber = nil
        dictationTranscriber = nil
    }
}
