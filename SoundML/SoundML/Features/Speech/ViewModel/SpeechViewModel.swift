//
//  SpeechViewModel.swift
//  SoundML
//
//  Created by 백현진 on 5/29/26.
//

import Combine
import Foundation

struct TranscriptDisplaySegment: Identifiable {
    let id = UUID()
    let text: String
    let annotationKind: TranscriptAnnotationKind?
}

@MainActor
final class SpeechViewModel: ObservableObject {
    @Published private(set) var rawTranscript = ""
    @Published private(set) var transcript = ""
    @Published private(set) var transcriptSegments: [TranscriptDisplaySegment] = []
    @Published private(set) var isRecording = false
    @Published var errorMessage: String?

    private let speechRecognitionService: SpeechRecognitionService
    private let transcriptNormalizer: TranscriptNormalizing

    init(
        speechRecognitionService: SpeechRecognitionService,
        transcriptNormalizer: TranscriptNormalizing = TranscriptNormalizer()
    ) {
        self.speechRecognitionService = speechRecognitionService
        self.transcriptNormalizer = transcriptNormalizer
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

    func runConsoleNormalizationTest() {
        let sampleTranscript = "  오늘 할 일은   아삽으로 처리하고, Slack 에 공유해 주세요. 에이셉은 Jira랑 겹치면 안 됩니다  "
        rawTranscript = sampleTranscript
        let normalizationResult = transcriptNormalizer.normalizeWithAnnotations(sampleTranscript)
        applyNormalizationResult(normalizationResult)
    }

    private func bindSpeechRecognitionService() {
        speechRecognitionService.onTranscript = { [weak self] transcript in
            Task { @MainActor in
                guard let self else { return }

                let normalizationResult = self.transcriptNormalizer.normalizeWithAnnotations(transcript)
                self.rawTranscript = transcript
                self.applyNormalizationResult(normalizationResult)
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

    private func applyNormalizationResult(_ result: TranscriptNormalizationResult) {
        transcript = result.text
        transcriptSegments = makeDisplaySegments(from: result)
    }

    private func makeDisplaySegments(from result: TranscriptNormalizationResult) -> [TranscriptDisplaySegment] {
        guard !result.text.isEmpty else {
            return []
        }

        var segments: [TranscriptDisplaySegment] = []
        var cursor = result.text.startIndex
        let annotations = result.annotations.sorted { $0.range.lowerBound < $1.range.lowerBound }

        for annotation in annotations {
            if cursor < annotation.range.lowerBound {
                segments.append(
                    TranscriptDisplaySegment(
                        text: String(result.text[cursor..<annotation.range.lowerBound]),
                        annotationKind: nil
                    )
                )
            }

            segments.append(
                TranscriptDisplaySegment(
                    text: String(result.text[annotation.range]),
                    annotationKind: annotation.kind
                )
            )

            cursor = annotation.range.upperBound
        }

        if cursor < result.text.endIndex {
            segments.append(
                TranscriptDisplaySegment(
                    text: String(result.text[cursor..<result.text.endIndex]),
                    annotationKind: nil
                )
            )
        }

        return segments
    }
}
