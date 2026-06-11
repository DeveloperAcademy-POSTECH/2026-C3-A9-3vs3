//
//  TranslatorTextFactory.swift
//  SoundML
//
//  Created by 한민주 on 6/9/26.
//

import SwiftUI

struct TranslatorTextFactory {
    struct Style {
        let fontSize: CGFloat
        let tagFontSize: CGFloat
        let tagBaselineOffset: CGFloat
        let kern: CGFloat

        static let translator = Style(
            fontSize: 20,
            tagFontSize: 8,
            tagBaselineOffset: 7,
            kern: 0
        )

        static let speech = Style(
            fontSize: 24,
            tagFontSize: 10,
            tagBaselineOffset: 9,
            kern: -0.6
        )
    }

    static var placeholder: AttributedString {
        var string = AttributedString("번역 결과가 여기에 표시됩니다.")
        string.font = .pretendard(.medium, size: 20)
        string.foregroundColor = Color("Gray#1")
        return string
    }

    static func plainText(_ text: String) -> AttributedString {
        plainText(text, color: .white, style: .translator)
    }

    static func plainText(
        _ text: String,
        color: Color,
        style: Style
    ) -> AttributedString {
        var string = AttributedString(text)
        string.font = .pretendard(.medium, size: style.fontSize)
        string.kern = style.kern
        string.foregroundColor = color
        return string
    }

    static func make(
        text: String,
        annotations: [TranscriptTextAnnotation],
        annotationColor: Color? = nil,
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        make(
            text: text,
            annotations: annotations,
            defaultColor: .white,
            annotationColor: annotationColor,
            style: .translator,
            linkFor: linkFor
        )
    }

    static func make(
        text: String,
        annotations: [TranscriptTextAnnotation],
        defaultColor: Color,
        annotationColor: Color? = nil,
        style: Style,
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        var attributedString = AttributedString()
        var cursor = text.startIndex
        var tagNumber = 1

        for annotation in annotations.sorted(by: { $0.range.lowerBound < $1.range.lowerBound }) {
            if cursor < annotation.range.lowerBound {
                attributedString.append(
                    plainText(
                        String(text[cursor..<annotation.range.lowerBound]),
                        color: defaultColor,
                        style: style
                    )
                )
            }

            attributedString.append(
                taggedText(
                    String(text[annotation.range]),
                    annotation: annotation,
                    tagNumber: annotation.kind == .switchedPangyoWord ? tagNumber : nil,
                    annotationColor: annotationColor,
                    style: style,
                    linkFor: linkFor
                )
            )

            if annotation.kind == .switchedPangyoWord {
                tagNumber += 1
            }
            cursor = annotation.range.upperBound
        }

        if cursor < text.endIndex {
            attributedString.append(
                plainText(
                    String(text[cursor..<text.endIndex]),
                    color: defaultColor,
                    style: style
                )
            )
        }

        return attributedString
    }

    static func make(
        segments: [TranscriptDisplaySegment],
        fallbackText: String,
        fallbackColor: Color,
        defaultColor: Color,
        annotationColor: Color? = nil,
        style: Style = .speech,
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        guard !segments.isEmpty else {
            return plainText(fallbackText, color: fallbackColor, style: style)
        }

        return segments.reduce(into: AttributedString()) { attributedString, segment in
            attributedString.append(
                segmentText(
                    segment,
                    defaultColor: defaultColor,
                    annotationColor: annotationColor,
                    style: style,
                    linkFor: linkFor
                )
            )
        }
    }

    private static func taggedText(
        _ text: String,
        annotation: TranscriptTextAnnotation,
        tagNumber: Int?,
        annotationColor: Color? = nil,
        style: Style,
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        let color = annotationColor ?? color(for: annotation.kind)
        var string = AttributedString(text)
        string.font = .pretendard(.medium, size: style.fontSize)
        string.kern = style.kern
        string.foregroundColor = color
        string.underlineStyle = .single

        if let word = annotation.word {
            string.link = linkFor(word)
        }

        guard let tagNumber else {
            return string
        }

        var tagString = AttributedString("\(tagNumber)")
        tagString.font = .pretendard(.semibold, size: style.tagFontSize)
        tagString.kern = 0
        tagString.foregroundColor = color
        tagString.baselineOffset = style.tagBaselineOffset

        if let word = annotation.word {
            tagString.link = linkFor(word)
        }

        string.append(tagString)
        return string
    }

    private static func segmentText(
        _ segment: TranscriptDisplaySegment,
        defaultColor: Color,
        annotationColor: Color?,
        style: Style,
        linkFor: (PangyoWordDTO) -> URL?
    ) -> AttributedString {
        guard let annotationKind = segment.annotationKind else {
            return plainText(segment.text, color: defaultColor, style: style)
        }

        let annotation = TranscriptTextAnnotation(
            range: segment.text.startIndex..<segment.text.endIndex,
            kind: annotationKind,
            word: segment.word
        )

        return taggedText(
            segment.text,
            annotation: annotation,
            tagNumber: segment.tagNumber,
            annotationColor: annotationColor,
            style: style,
            linkFor: linkFor
        )
    }

    private static func color(for annotationKind: TranscriptAnnotationKind) -> Color {
        switch annotationKind {
        case .preservedTerm:
            return .blue
        case .switchedPangyoWord:
            return .green
        }
    }
}
