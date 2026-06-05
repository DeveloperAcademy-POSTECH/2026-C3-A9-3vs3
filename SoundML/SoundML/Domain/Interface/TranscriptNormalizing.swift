//
//  TranscriptNormalizing.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

protocol TranscriptNormalizing {
    func normalize(_ transcript: String) -> String
    func normalizeWithAnnotations(_ transcript: String) -> TranscriptNormalizationResult
}
