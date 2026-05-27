//
//  SpeechRecognitionError.swift
//  SoundML
//
//  Created by 백현진 on 5/27/26.
//

import Foundation

enum SpeechRecognitionError: LocalizedError {
    case speechRecognizerUnavailable
    case speechPermissionDenied
    case microphonePermissionDenied
    case audioEngineUnavailable
    case recognitionAlreadyRunning

    var errorDescription: String? {
        switch self {
        case .speechRecognizerUnavailable:
            return "음성 인식기를 사용할 수 없습니다."
        case .speechPermissionDenied:
            return "음성 인식 권한이 필요합니다."
        case .microphonePermissionDenied:
            return "마이크 권한이 필요합니다."
        case .audioEngineUnavailable:
            return "오디오 입력을 시작할 수 없습니다."
        case .recognitionAlreadyRunning:
            return "이미 음성 인식이 진행 중입니다."
        }
    }
}
