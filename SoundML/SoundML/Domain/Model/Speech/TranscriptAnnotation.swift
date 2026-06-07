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
    let word: PangyoWordDTO?

    init(
        range: Range<String.Index>,
        kind: TranscriptAnnotationKind,
        word: PangyoWordDTO? = nil
    ) {
        self.range = range
        self.kind = kind
        self.word = word
    }
}

struct TranscriptNormalizationResult {
    let sourceText: String
    let sourceAnnotations: [TranscriptTextAnnotation]
    let text: String
    let annotations: [TranscriptTextAnnotation]
}
