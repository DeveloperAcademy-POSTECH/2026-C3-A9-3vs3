//
//  TranscriptAnnotation.swift
//  SoundML
//
//  Created by 백현진 on 6/2/26.
//

import Foundation

enum TranscriptAnnotationKind {
    case preservedTerm
    case switchedPangyoWord
}

struct TranscriptTextAnnotation {
    let range: Range<String.Index>
    let kind: TranscriptAnnotationKind
}

struct TranscriptNormalizationResult {
    let text: String
    let annotations: [TranscriptTextAnnotation]
}
