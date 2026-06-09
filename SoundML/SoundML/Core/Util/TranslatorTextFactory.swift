//
//  TranslatorTextFactory.swift
//  SoundML
//
//  Created by 한민주 on 6/9/26.
//

import SwiftUI

struct TranslatorTextFactory {
    static var placeholder: AttributedString {
        var string = AttributedString("번역 결과가 여기에 표시됩니다.")
        string.font = .pretendard(.medium, size: 20)
        string.foregroundColor = Color("Gray#2")
        return string
    }

    static func plainText(_ text: String) -> AttributedString {
        var string = AttributedString(text)
        string.font = .pretendard(.medium, size: 20)
        string.foregroundColor = .white
        return string
    }

    static func make(
        text: String,
        annotations: [TranscriptTextAnnotation],
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        var attributedString = AttributedString()
        var cursor = text.startIndex
        var tagNumber = 1

        for annotation in annotations.sorted(by: { $0.range.lowerBound < $1.range.lowerBound }) {
            if cursor < annotation.range.lowerBound {
                attributedString.append(plainText(String(text[cursor..<annotation.range.lowerBound])))
            }

            attributedString.append(
                taggedText(
                    String(text[annotation.range]),
                    annotation: annotation,
                    tagNumber: annotation.kind == .switchedPangyoWord ? tagNumber : nil,
                    linkFor: linkFor
                )
            )

            if annotation.kind == .switchedPangyoWord {
                tagNumber += 1
            }
            cursor = annotation.range.upperBound
        }

        if cursor < text.endIndex {
            attributedString.append(plainText(String(text[cursor..<text.endIndex])))
        }

        return attributedString
    }

    private static func taggedText(
        _ text: String,
        annotation: TranscriptTextAnnotation,
        tagNumber: Int?,
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        let color = color(for: annotation.kind)
        var string = AttributedString(text)
        string.font = .pretendard(.medium, size: 20)
        string.foregroundColor = color
        string.underlineStyle = .single

        if let word = annotation.word {
            string.link = linkFor(word)
        }

        guard let tagNumber else {
            return string
        }

        var tagString = AttributedString("\(tagNumber)")
        tagString.font = .pretendard(.semibold, size: 8)
        tagString.foregroundColor = color
        tagString.baselineOffset = 7

        if let word = annotation.word {
            tagString.link = linkFor(word)
        }

        string.append(tagString)
        return string
    }

    private static func color(for annotationKind: TranscriptAnnotationKind) -> Color {
        switch annotationKind {
        case .preservedTerm:
            return .blue
        case .switchedPangyoWord:
            return .red
        }
    }
}
