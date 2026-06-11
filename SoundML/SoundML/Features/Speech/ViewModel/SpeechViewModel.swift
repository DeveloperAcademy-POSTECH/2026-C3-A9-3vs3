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
    @Published private(set) var rawTranscript = ""
    @Published private(set) var rawTranscriptSegments: [TranscriptDisplaySegment] = []
    @Published private(set) var transcript = ""
    @Published private(set) var transcriptSegments: [TranscriptDisplaySegment] = []
    @Published private(set) var isRecording = false
    @Published private(set) var isRecognitionTransitioning = false
    @Published private(set) var audioLevel: CGFloat = 0
    @Published var errorMessage: String?

    private let speechRecognitionService: SpeechRecognitionService
    private let transcriptNormalizer: TranscriptNormalizing
    private let silenceThreshold: Float = 0.03
    private let silenceDuration: Duration = .seconds(2)
    private let transcriptResetShrinkThreshold = 8
    private var silenceStopTask: Task<Void, Never>?
    private var recognitionState: RecognitionState = .idle {
        didSet {
            isRecording = recognitionState == .recording
            isRecognitionTransitioning = recognitionState.isTransitioning
        }
    }

    init(
        speechRecognitionService: SpeechRecognitionService,
        transcriptNormalizer: TranscriptNormalizing
    ) {
        self.speechRecognitionService = speechRecognitionService
        self.transcriptNormalizer = transcriptNormalizer
        bindSpeechRecognitionService()
    }
    
    convenience init() {
        self.init(
            speechRecognitionService: SpeechRecognitionService(),
            transcriptNormalizer: TranscriptNormalizer()
        )
    }
    
//MARK: - STT
    func startRecognition() {
        guard recognitionState == .idle else {
            return
        }

        recognitionState = .starting

        Task {
            do {
                cancelSilenceStopTask()
                resetTranscript()
                try await speechRecognitionService.startRecognition()
                recognitionState = speechRecognitionService.isRecording ? .recording : .idle
                errorMessage = nil
            } catch {
                handleError(error)
            }
        }
    }

    func stopRecognition() {
        cancelSilenceStopTask()

        guard recognitionState == .recording || speechRecognitionService.isRecording else {
            return
        }

        recognitionState = .stopping

        #if DEBUG
        print("[SpeechViewModel] stopRecognition() called. wasRecording=\(isRecording)")
        #endif

        Task {
            await speechRecognitionService.stopRecognition()
            recognitionState = .idle
            audioLevel = 0

            #if DEBUG
            print("[SpeechViewModel] stopRecognition() completed. isRecording=\(isRecording)")
            #endif
        }
    }

    func toggleRecognition() {
        guard !isRecognitionTransitioning else {
            return
        }

        if recognitionState == .recording {
            stopRecognition()
        } else if recognitionState == .idle {
            startRecognition()
        }
    }

    private func bindSpeechRecognitionService() {
        speechRecognitionService.onTranscript = { [weak self] transcript in
            Task { @MainActor in
                guard let self else { return }

                guard !self.shouldStopForTranscriptReset(nextTranscript: transcript) else {
                    self.handleTranscriptReset()
                    return
                }

                let normalizationResult = self.transcriptNormalizer.normalizeWithAnnotations(transcript)
                self.applyNormalizationResult(normalizationResult)
            }
        }

        speechRecognitionService.onError = { [weak self] error in
            Task { @MainActor in
                self?.handleError(error)
            }
        }

        speechRecognitionService.onAudioLevel = { [weak self] level in
            self?.handleAudioLevel(level)
        }

        speechRecognitionService.onInputBufferOverflow = { [weak self] in
            self?.handleInputBufferOverflow()
        }
    }

    private func handleError(_ error: Error) {
        cancelSilenceStopTask()
        errorMessage = error.localizedDescription
        recognitionState = speechRecognitionService.isRecording ? .recording : .idle
    }

    private func resetTranscript() {
        rawTranscript = ""
        rawTranscriptSegments = []
        transcript = ""
        transcriptSegments = []
    }

    private func applyNormalizationResult(_ result: TranscriptNormalizationResult) {
        rawTranscript = result.sourceText
        rawTranscriptSegments = makeDisplaySegments(
            text: result.sourceText,
            annotations: result.sourceAnnotations
        )
        transcript = result.text
        transcriptSegments = makeDisplaySegments(
            text: result.text,
            annotations: result.annotations
        )
    }

    private func makeDisplaySegments(
        text: String,
        annotations: [TranscriptTextAnnotation]
    ) -> [TranscriptDisplaySegment] {
        guard !text.isEmpty else {
            return []
        }

        var segments: [TranscriptDisplaySegment] = []
        var cursor = text.startIndex
        let sortedAnnotations = annotations.sorted { $0.range.lowerBound < $1.range.lowerBound }
        var tagNumber = 1

        for annotation in sortedAnnotations {
            if cursor < annotation.range.lowerBound {
                segments.append(
                    TranscriptDisplaySegment(
                        text: String(text[cursor..<annotation.range.lowerBound]),
                        annotationKind: nil,
                        tagNumber: nil,
                        word: nil
                    )
                )
            }

            let segmentTagNumber: Int?
            if annotation.kind == .switchedPangyoWord {
                segmentTagNumber = tagNumber
                tagNumber += 1
            } else {
                segmentTagNumber = nil
            }

            segments.append(
                TranscriptDisplaySegment(
                    text: String(text[annotation.range]),
                    annotationKind: annotation.kind,
                    tagNumber: segmentTagNumber,
                    word: annotation.word
                )
            )

            cursor = annotation.range.upperBound
        }

        if cursor < text.endIndex {
            segments.append(
                TranscriptDisplaySegment(
                    text: String(text[cursor..<text.endIndex]),
                    annotationKind: nil,
                    tagNumber: nil,
                    word: nil
                )
            )
        }

        return segments
    }

    private func handleAudioLevel(_ level: Float) {
        let targetLevel = CGFloat(level)
        let smoothing: CGFloat = targetLevel > audioLevel ? 0.45 : 0.18
        audioLevel += (targetLevel - audioLevel) * smoothing

        guard recognitionState == .recording else {
            cancelSilenceStopTask()
            return
        }

        if level > silenceThreshold {
            cancelSilenceStopTask()
        } else {
            scheduleSilenceStopTaskIfNeeded()
        }
    }

    private func scheduleSilenceStopTaskIfNeeded() {
        guard silenceStopTask == nil else {
            return
        }

        silenceStopTask = Task { @MainActor in
            try? await Task.sleep(for: silenceDuration)

            guard !Task.isCancelled,
                  recognitionState == .recording else {
                return
            }

            #if DEBUG
            print("[SpeechViewModel] silence detected for \(silenceDuration). stop recognition.")
            #endif

            stopRecognition()
        }
    }

    private func cancelSilenceStopTask() {
        silenceStopTask?.cancel()
        silenceStopTask = nil
    }

    private func handleInputBufferOverflow() {
        guard recognitionState == .recording else {
            return
        }

        #if DEBUG
        print("[SpeechViewModel] input buffer overflow detected. stop recognition.")
        #endif

        stopRecognition()
    }

    private func shouldStopForTranscriptReset(nextTranscript: String) -> Bool {
        guard recognitionState == .recording else {
            return false
        }

        let previousText = rawTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        let nextText = nextTranscript.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !previousText.isEmpty else {
            return false
        }

        return nextText.isEmpty || nextText.count + transcriptResetShrinkThreshold < previousText.count
    }

    private func handleTranscriptReset() {
        #if DEBUG
        print("[SpeechViewModel] transcript reset detected. stop recognition.")
        #endif

        stopRecognition()
    }
}

private enum RecognitionState: Equatable {
    case idle
    case starting
    case recording
    case stopping

    var isTransitioning: Bool {
        switch self {
        case .starting, .stopping:
            return true
        case .idle, .recording:
            return false
        }
    }
}
