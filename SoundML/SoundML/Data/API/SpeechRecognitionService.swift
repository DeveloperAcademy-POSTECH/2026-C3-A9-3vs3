//
//  SpeechRecognitionService.swift
//  SoundML
//
//  Created by 백현진 on 5/27/26.
//

@preconcurrency import AVFoundation
import Foundation
import Speech

@MainActor
final class SpeechRecognitionService {
    private let audioEngine = AVAudioEngine()
    private let locale: Locale
    private let contextualStrings: [String]

    private var analyzer: SpeechAnalyzer?
    private var speechTranscriber: SpeechTranscriber?
    private var dictationTranscriber: DictationTranscriber?
    private var inputContinuation: AsyncStream<AnalyzerInput>.Continuation?
    private var analyzerTask: Task<Void, Never>?
    private var resultTask: Task<Void, Never>?
    private var shouldReportRecognitionErrors = true
    private var recognitionSessionID = UUID()

    private(set) var transcript: String?

    var onTranscript: ((String) -> Void)?
    var onError: ((Error) -> Void)?
    var onAudioLevel: (@MainActor @Sendable (Float) -> Void)?

    convenience init(locale: Locale = Locale(identifier: "ko-KR")) {
        self.init(locale: locale, contextualStrings: ProperNoun.contextualStrings)
    }

    init(locale: Locale, contextualStrings: [String]) {
        self.locale = locale
        self.contextualStrings = contextualStrings
    }

    @MainActor
    var isRecording: Bool {
        audioEngine.isRunning
    }

    /// 마이크 권한, Speech 권한 요청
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

        shouldReportRecognitionErrors = true
        let sessionID = UUID()
        recognitionSessionID = sessionID
        transcript = nil

        let modules = try await makeSpeechModules()

        if let installationRequest = try await AssetInventory.assetInstallationRequest(supporting: modules) {
            try await installationRequest.downloadAndInstall()
        }

        let inputNode = audioEngine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)

        guard let analysisFormat = await SpeechAnalyzer.bestAvailableAudioFormat(
            compatibleWith: modules,
            considering: inputFormat
        ) else {
            throw SpeechRecognitionError.audioEngineUnavailable
        }

        let context = AnalysisContext()
        context.contextualStrings[.general] = Array(contextualStrings.prefix(100))

        #if DEBUG
        print("[SpeechRecognitionService] contextualStrings count: \(context.contextualStrings[.general]?.count ?? 0)")
        #endif

        let analyzer = SpeechAnalyzer(modules: modules)
        try await analyzer.setContext(context)
        try await analyzer.prepareToAnalyze(in: analysisFormat)

        let (inputSequence, inputBuilder) = AsyncStream.makeStream(
            of: AnalyzerInput.self,
            bufferingPolicy: .bufferingNewest(3)
        )
        let audioConverter = Self.makeAudioConverter(from: inputFormat, to: analysisFormat)

        self.analyzer = analyzer
        self.inputContinuation = inputBuilder

        startSelectedResultTask(sessionID: sessionID)
        startAnalyzerTask(analyzer: analyzer, inputSequence: inputSequence, sessionID: sessionID)
        installAudioTap(
            inputNode: inputNode,
            inputFormat: inputFormat,
            analysisFormat: analysisFormat,
            audioConverter: audioConverter,
            inputBuilder: inputBuilder
        )

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        audioEngine.prepare()

        do {
            try audioEngine.start()
        } catch {
            cleanupRecognition(cancelAnalyzer: true, reportCleanupError: false)
            throw error
        }
    }

    func stopRecognition() {
        shouldReportRecognitionErrors = false
        cleanupRecognition(cancelAnalyzer: true, reportCleanupError: true)
    }

    /// transcriptionOptions:
    ///
    /// 특정 단어와 구문을 편집된(가려진) 형태로 대체
    /// 해당 옵션이 활성화 될 경우 욕설이 별표(*) 형태로 대체되어 전사됨
    private func makeSpeechModules() async throws -> [any SpeechModule] {
        if SpeechTranscriber.isAvailable,
           let supportedLocale = await SpeechTranscriber.supportedLocale(equivalentTo: locale) {
            let transcriber = SpeechTranscriber(
                locale: supportedLocale,
                transcriptionOptions: [.etiquetteReplacements],
                reportingOptions: [.volatileResults, .fastResults],
                attributeOptions: [.transcriptionConfidence]
            )

            speechTranscriber = transcriber
            dictationTranscriber = nil

            return [transcriber]
        }

        guard let supportedLocale = await DictationTranscriber.supportedLocale(equivalentTo: locale) else {
            throw SpeechRecognitionError.speechRecognizerUnavailable
        }

        let transcriber = DictationTranscriber(
            locale: supportedLocale,
            contentHints: [.shortForm],
            transcriptionOptions: [.punctuation],
            reportingOptions: [.volatileResults, .frequentFinalization],
            attributeOptions: []
        )

        speechTranscriber = nil
        dictationTranscriber = transcriber

        return [transcriber]
    }

    private func startSelectedResultTask(sessionID: UUID) {
        if let speechTranscriber {
            startResultTask(for: speechTranscriber, sessionID: sessionID)
            return
        }

        if let dictationTranscriber {
            startResultTask(for: dictationTranscriber, sessionID: sessionID)
        }
    }

    private func startResultTask(for transcriber: DictationTranscriber, sessionID: UUID) {
        resultTask = Task { [weak self] in
            do {
                for try await result in transcriber.results {
                    let transcription = String(result.text.characters)

                    await MainActor.run {
                        guard let self,
                              self.shouldReportRecognitionErrors,
                              self.recognitionSessionID == sessionID else {
                            return
                        }

                        self.transcript = transcription
                        self.onTranscript?(transcription)
                    }
                }
            } catch {
                await MainActor.run {
                    guard let self,
                          self.shouldReportRecognitionErrors,
                          self.recognitionSessionID == sessionID else {
                        return
                    }

                    self.onError?(error)
                    self.cleanupRecognition(cancelAnalyzer: true, reportCleanupError: true)
                }
            }
        }
    }

    private func startResultTask(for transcriber: SpeechTranscriber, sessionID: UUID) {
        resultTask = Task { [weak self] in
            do {
                for try await result in transcriber.results {
                    let transcription = String(result.text.characters)

                    await MainActor.run {
                        guard let self,
                              self.shouldReportRecognitionErrors,
                              self.recognitionSessionID == sessionID else {
                            return
                        }

                        self.transcript = transcription
                        self.onTranscript?(transcription)
                    }
                }
            } catch {
                await MainActor.run {
                    guard let self,
                          self.shouldReportRecognitionErrors,
                          self.recognitionSessionID == sessionID else {
                        return
                    }

                    self.onError?(error)
                    self.cleanupRecognition(cancelAnalyzer: true, reportCleanupError: true)
                }
            }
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
                          self.shouldReportRecognitionErrors,
                          self.recognitionSessionID == sessionID else {
                        return
                    }

                    self.onError?(error)
                    self.cleanupRecognition(cancelAnalyzer: true, reportCleanupError: true)
                }
            }
        }
    }

    private func installAudioTap(
        inputNode: AVAudioInputNode,
        inputFormat: AVAudioFormat,
        analysisFormat: AVAudioFormat,
        audioConverter: AVAudioConverter?,
        inputBuilder: AsyncStream<AnalyzerInput>.Continuation
    ) {
        let audioLevelHandler = onAudioLevel

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { buffer, _ in
            let audioLevel = Self.normalizedAudioLevel(from: buffer)

            Task { @MainActor in
                audioLevelHandler?(audioLevel)
            }

            let analyzerBuffer: AVAudioPCMBuffer?

            if let audioConverter {
                analyzerBuffer = Self.convert(buffer, using: audioConverter, to: analysisFormat)
            } else {
                analyzerBuffer = buffer
            }

            guard let analyzerBuffer else {
                return
            }

            inputBuilder.yield(AnalyzerInput(buffer: analyzerBuffer))
        }
    }

    private func cleanupRecognition(cancelAnalyzer: Bool, reportCleanupError: Bool) {
        audioEngine.stop()
        onAudioLevel?(0)

        if inputContinuation != nil {
            audioEngine.inputNode.removeTap(onBus: 0)
        }

        inputContinuation?.finish()
        inputContinuation = nil

        if cancelAnalyzer {
            analyzerTask?.cancel()
            resultTask?.cancel()
            let analyzer = analyzer

            Task {
                await analyzer?.cancelAndFinishNow()
            }
        } else {
            let analyzer = analyzer

            Task {
                do {
                    try await analyzer?.finalizeAndFinishThroughEndOfInput()
                } catch {
                    await MainActor.run {
                        if reportCleanupError {
                            self.onError?(error)
                        }
                    }
                }
            }
        }

        analyzerTask = nil
        resultTask = nil
        analyzer = nil
        speechTranscriber = nil
        dictationTranscriber = nil

        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            if reportCleanupError {
                onError?(error)
            }
        }
    }

    private static func makeAudioConverter(
        from inputFormat: AVAudioFormat,
        to outputFormat: AVAudioFormat
    ) -> AVAudioConverter? {
        guard inputFormat.sampleRate != outputFormat.sampleRate ||
                inputFormat.channelCount != outputFormat.channelCount ||
                inputFormat.commonFormat != outputFormat.commonFormat else {
            return nil
        }

        return AVAudioConverter(from: inputFormat, to: outputFormat)
    }

    private static func normalizedAudioLevel(from buffer: AVAudioPCMBuffer) -> Float {
        guard let channelData = buffer.floatChannelData?.pointee,
              buffer.frameLength > 0 else {
            return 0
        }

        let frameCount = Int(buffer.frameLength)
        var sumOfSquares: Float = 0

        for index in 0..<frameCount {
            let sample = channelData[index]
            sumOfSquares += sample * sample
        }

        let rootMeanSquare = sqrt(sumOfSquares / Float(frameCount))
        let decibels = 20 * log10(max(rootMeanSquare, 0.000_001))

        return min(max((decibels + 50) / 50, 0), 1)
    }

    private static func convert(
        _ buffer: AVAudioPCMBuffer,
        using audioConverter: AVAudioConverter,
        to outputFormat: AVAudioFormat
    ) -> AVAudioPCMBuffer? {
        let outputFrameCapacity = AVAudioFrameCount(
            Double(buffer.frameLength) * outputFormat.sampleRate / buffer.format.sampleRate
        ) + 1

        guard let outputBuffer = AVAudioPCMBuffer(
            pcmFormat: outputFormat,
            frameCapacity: outputFrameCapacity
        ) else {
            return nil
        }

        var conversionError: NSError?
        var didProvideInput = false
        let status = audioConverter.convert(to: outputBuffer, error: &conversionError) { _, outStatus in
            guard !didProvideInput else {
                outStatus.pointee = .noDataNow
                return nil
            }

            didProvideInput = true
            outStatus.pointee = .haveData
            return buffer
        }

        guard conversionError == nil else {
            return nil
        }

        switch status {
        case .haveData, .inputRanDry:
            return outputBuffer
        case .endOfStream, .error:
            return nil
        @unknown default:
            return nil
        }
    }
}
