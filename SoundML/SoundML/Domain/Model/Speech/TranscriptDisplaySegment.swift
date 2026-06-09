//
//  TranscriptDisplaySegment.swift
//  SoundML
//
//  Created by 백현진 on 6/9/26.
//

import Foundation

struct TranscriptDisplaySegment: Identifiable {
    let id = UUID()
    let text: String
    let annotationKind: TranscriptAnnotationKind?
    let tagNumber: Int?
    let word: PangyoWordDTO?
}
