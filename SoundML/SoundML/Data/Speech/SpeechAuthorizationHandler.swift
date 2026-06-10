//
//  SpeechAuthorizationHandler.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

@preconcurrency import AVFoundation
import Foundation
import Speech

struct SpeechAuthorizationHandler {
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
}
