//
//  SpeechResultHandler.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

import Foundation
import Speech

enum SpeechResultHandler {
    static func makeResultTask(
        for transcriber: DictationTranscriber,
        shouldAcceptResult: @escaping @MainActor () -> Bool,
        onTranscript: @escaping @MainActor (String) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) -> Task<Void, Never> {
        Task {
            do {
                for try await result in transcriber.results {
                    let transcription = String(result.text.characters)

                    await MainActor.run {
                        guard shouldAcceptResult() else {
                            return
                        }

                        onTranscript(transcription)
                    }
                }
            } catch {
                await MainActor.run {
                    guard shouldAcceptResult() else {
                        return
                    }

                    onError(error)
                }
            }
        }
    }

    static func makeResultTask(
        for transcriber: SpeechTranscriber,
        shouldAcceptResult: @escaping @MainActor () -> Bool,
        onTranscript: @escaping @MainActor (String) -> Void,
        onError: @escaping @MainActor (Error) -> Void
    ) -> Task<Void, Never> {
        Task {
            do {
                for try await result in transcriber.results {
                    let transcription = String(result.text.characters)

                    await MainActor.run {
                        guard shouldAcceptResult() else {
                            return
                        }

                        onTranscript(transcription)
                    }
                }
            } catch {
                await MainActor.run {
                    guard shouldAcceptResult() else {
                        return
                    }

                    onError(error)
                }
            }
        }
    }
}
