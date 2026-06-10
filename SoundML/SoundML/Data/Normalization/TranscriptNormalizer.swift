//
//  TranscriptNormalizer.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct TranscriptNormalizer: TranscriptNormalizing {
    private let textPreprocessor: TextPreprocessing
    private let preservedTermDetector: PreservedTermDetecting
    private let dictionaryMatcher: DictionaryMatching
    private let particleHandler: ParticleHandling
    private let isDebugPrintEnabled: Bool

    init(
        textPreprocessor: TextPreprocessing = TextPreprocessor(),
        preservedTermDetector: PreservedTermDetecting = PreservedTermDetector(),
        dictionaryMatcher: DictionaryMatching = DictionaryMatcher(),
        particleHandler: ParticleHandling = ParticleHandler(),
        isDebugPrintEnabled: Bool = true
    ) {
        self.textPreprocessor = textPreprocessor
        self.preservedTermDetector = preservedTermDetector
        self.dictionaryMatcher = dictionaryMatcher
        self.particleHandler = particleHandler
        self.isDebugPrintEnabled = isDebugPrintEnabled
    }

    func normalize(_ transcript: String) -> String {
        normalizeWithAnnotations(transcript).text
    }

    func normalizeWithAnnotations(_ transcript: String) -> TranscriptNormalizationResult {
        debugPrint("===== TranscriptNormalizer START =====")
        debugPrint("[Input] \(transcript)")

        let preprocessedText = textPreprocessor.preprocess(transcript)
        debugPrint("[TextPreprocessor] \(preprocessedText)")

        let preservedSpans = preservedTermDetector.detect(in: preprocessedText)
        debugPrint("[PreservedTermDetector] \(describeSpans(preservedSpans, in: preprocessedText))")

        let dictionaryMatches = dictionaryMatcher.match(in: preprocessedText, excluding: preservedSpans)
        debugPrint("[DictionaryMatcher] \(describeMatches(dictionaryMatches, in: preprocessedText))")

        let particleMatches = particleHandler.applyParticles(to: dictionaryMatches, in: preprocessedText)
        debugPrint("[ParticleHandler] \(describeParticleMatches(particleMatches, in: preprocessedText))")

        let normalizedResult = applyReplacements(
            particleMatches,
            preservedSpans: preservedSpans,
            to: preprocessedText
        )
        debugPrint("[TranscriptNormalizer] \(normalizedResult.text)")
        debugPrint("[Annotations] \(describeAnnotations(normalizedResult.annotations, in: normalizedResult.text))")
        debugPrint("===== TranscriptNormalizer END =====")

        return normalizedResult
    }

    private func applyReplacements(
        _ matches: [DictionaryTermMatch],
        preservedSpans: [TextSpan],
        to text: String
    ) -> TranscriptNormalizationResult {
        var normalizedText = ""
        var annotations: [TranscriptTextAnnotation] = []
        var cursor = text.startIndex
        let sortedMatches = matches.sorted { $0.aliasRange.lowerBound < $1.aliasRange.lowerBound }

        for match in sortedMatches {
            appendText(
                String(text[cursor..<match.aliasRange.lowerBound]),
                sourceRange: cursor..<match.aliasRange.lowerBound,
                sourceText: text,
                preservedSpans: preservedSpans,
                to: &normalizedText,
                annotations: &annotations
            )

            let replacement = replacement(for: match)
            let replacementLowerBound = normalizedText.endIndex
            normalizedText += replacement.text
            let annotationUpperBound = normalizedText.index(
                replacementLowerBound,
                offsetBy: replacement.annotationText.count
            )

            if replacementLowerBound < annotationUpperBound {
                annotations.append(
                    TranscriptTextAnnotation(
                        range: replacementLowerBound..<annotationUpperBound,
                        kind: .switchedPangyoWord,
                        word: match.word
                    )
                )
            }

            cursor = replacement.range.upperBound
        }

        appendText(
            String(text[cursor..<text.endIndex]),
            sourceRange: cursor..<text.endIndex,
            sourceText: text,
            preservedSpans: preservedSpans,
            to: &normalizedText,
            annotations: &annotations
        )

        let sourceResult = applySourceReplacements(
            matches: sortedMatches,
            preservedSpans: preservedSpans,
            to: text
        )

        return TranscriptNormalizationResult(
            sourceText: sourceResult.text,
            sourceAnnotations: sourceResult.annotations,
            text: normalizedText,
            annotations: annotations
        )
    }

    private func applySourceReplacements(
        matches: [DictionaryTermMatch],
        preservedSpans: [TextSpan],
        to text: String
    ) -> (text: String, annotations: [TranscriptTextAnnotation]) {
        var sourceText = ""
        var annotations: [TranscriptTextAnnotation] = []
        var cursor = text.startIndex

        for match in matches {
            appendText(
                String(text[cursor..<match.aliasRange.lowerBound]),
                sourceRange: cursor..<match.aliasRange.lowerBound,
                sourceText: text,
                preservedSpans: preservedSpans,
                to: &sourceText,
                annotations: &annotations
            )

            let sourceReplacement = sourceReplacement(for: match)
            let replacementLowerBound = sourceText.endIndex
            sourceText += sourceReplacement.text
            let annotationUpperBound = sourceText.index(
                replacementLowerBound,
                offsetBy: sourceReplacement.annotationText.count
            )

            if replacementLowerBound < annotationUpperBound {
                annotations.append(
                    TranscriptTextAnnotation(
                        range: replacementLowerBound..<annotationUpperBound,
                        kind: .switchedPangyoWord,
                        word: match.word
                    )
                )
            }

            cursor = sourceReplacement.range.upperBound
        }

        appendText(
            String(text[cursor..<text.endIndex]),
            sourceRange: cursor..<text.endIndex,
            sourceText: text,
            preservedSpans: preservedSpans,
            to: &sourceText,
            annotations: &annotations
        )

        return (sourceText, annotations)
    }

    private func sourceReplacement(for match: DictionaryTermMatch) -> (
        range: Range<String.Index>,
        text: String,
        annotationText: String
    ) {
        let sourceWord = match.word.word

        guard let particle = match.particle else {
            return (match.aliasRange, sourceWord, sourceWord)
        }

        switch particleHandler.particleAction(for: particle, replacementText: sourceWord) {
        case .keep:
            return (match.aliasRange, sourceWord, sourceWord)
        case .drop:
            return (
                match.aliasRange.lowerBound..<particle.range.upperBound,
                sourceWord,
                sourceWord
            )
        case .replace(let replacementParticle):
            return (
                match.aliasRange.lowerBound..<particle.range.upperBound,
                sourceWord + replacementParticle,
                sourceWord
            )
        }
    }

    private func appendText(
        _ textToAppend: String,
        sourceRange: Range<String.Index>,
        sourceText: String,
        preservedSpans: [TextSpan],
        to normalizedText: inout String,
        annotations: inout [TranscriptTextAnnotation]
    ) {
        let destinationLowerBound = normalizedText.endIndex
        normalizedText += textToAppend
        let destinationUpperBound = normalizedText.endIndex

        guard destinationLowerBound < destinationUpperBound else {
            return
        }

        for preservedSpan in preservedSpans where preservedSpan.range.overlaps(sourceRange) {
            let overlapLowerBound = max(sourceRange.lowerBound, preservedSpan.range.lowerBound)
            let overlapUpperBound = min(sourceRange.upperBound, preservedSpan.range.upperBound)
            guard overlapLowerBound < overlapUpperBound else {
                continue
            }

            let lowerOffset = sourceText.distance(from: sourceRange.lowerBound, to: overlapLowerBound)
            let upperOffset = sourceText.distance(from: sourceRange.lowerBound, to: overlapUpperBound)
            let annotationLowerBound = normalizedText.index(destinationLowerBound, offsetBy: lowerOffset)
            let annotationUpperBound = normalizedText.index(destinationLowerBound, offsetBy: upperOffset)

            annotations.append(
                TranscriptTextAnnotation(
                    range: annotationLowerBound..<annotationUpperBound,
                    kind: .preservedTerm
                )
            )
        }
    }

    private func replacement(for match: DictionaryTermMatch) -> (
        range: Range<String.Index>,
        text: String,
        annotationText: String
    ) {
        guard let particle = match.particle else {
            return (match.aliasRange, match.replacementText, match.replacementText)
        }

        switch particleHandler.particleAction(for: particle, replacementText: match.replacementText) {
        case .keep:
            return (match.aliasRange, match.replacementText, match.replacementText)
        case .drop:
            return (
                match.aliasRange.lowerBound..<particle.range.upperBound,
                match.replacementText,
                match.replacementText
            )
        case .replace(let replacementParticle):
            return (
                match.aliasRange.lowerBound..<particle.range.upperBound,
                match.replacementText + replacementParticle,
                match.replacementText
            )
        }
    }

    private func describeSpans(_ spans: [TextSpan], in text: String) -> String {
        guard !spans.isEmpty else {
            return "none"
        }

        return spans.map { span in
            "\"\(span.text)\" @ \(offsetDescription(span.range, in: text))"
        }.joined(separator: ", ")
    }

    private func describeMatches(_ matches: [DictionaryTermMatch], in text: String) -> String {
        guard !matches.isEmpty else {
            return "none"
        }

        return matches.map { match in
            "\"\(match.alias)\" -> \"\(match.replacementText)\" @ \(offsetDescription(match.aliasRange, in: text))"
        }.joined(separator: ", ")
    }

    private func describeParticleMatches(_ matches: [DictionaryTermMatch], in text: String) -> String {
        guard !matches.isEmpty else {
            return "none"
        }

        return matches.map { match in
            guard let particle = match.particle else {
                return "\"\(match.alias)\": particle none"
            }

            return "\"\(match.alias)\": particle \"\(particle.text)\" @ \(offsetDescription(particle.range, in: text)), policy \(describeAction(particleHandler.particleAction(for: particle, replacementText: match.replacementText)))"
        }.joined(separator: ", ")
    }

    private func describeAction(_ action: ParticleAction) -> String {
        switch action {
        case .keep:
            return "keep"
        case .drop:
            return "drop"
        case .replace(let replacement):
            return "replace(\(replacement))"
        }
    }

    private func describeAnnotations(_ annotations: [TranscriptTextAnnotation], in text: String) -> String {
        guard !annotations.isEmpty else {
            return "none"
        }

        return annotations.map { annotation in
            let kind: String

            switch annotation.kind {
            case .preservedTerm:
                kind = "blue preservedTerm"
            case .switchedPangyoWord:
                kind = "red switchedPangyoWord"
            }

            return "\"\(String(text[annotation.range]))\" @ \(offsetDescription(annotation.range, in: text)) \(kind)"
        }.joined(separator: ", ")
    }

    private func offsetDescription(_ range: Range<String.Index>, in text: String) -> String {
        let lowerOffset = text.distance(from: text.startIndex, to: range.lowerBound)
        let upperOffset = text.distance(from: text.startIndex, to: range.upperBound)

        return "\(lowerOffset)..<\(upperOffset)"
    }

    private func debugPrint(_ message: String) {
        #if DEBUG
        guard isDebugPrintEnabled else {
            return
        }

        print(message)
        #endif
    }
}
