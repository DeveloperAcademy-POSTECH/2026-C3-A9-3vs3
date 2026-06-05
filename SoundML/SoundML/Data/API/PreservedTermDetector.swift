//
//  PreservedTermDetector.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct PreservedTermDetector: PreservedTermDetecting {
    private let terms: [String]

    init(terms: [String] = ProperNoun.contextualStrings) {
        self.terms = terms.sorted { $0.count > $1.count }
    }

    func detect(in text: String) -> [TextSpan] {
        var spans: [TextSpan] = []

        for term in terms where !term.isEmpty {
            var searchStart = text.startIndex

            while searchStart < text.endIndex,
                  let range = text.range(of: term, options: [.caseInsensitive, .diacriticInsensitive], range: searchStart..<text.endIndex) {
                let span = TextSpan(range: range, text: String(text[range]))

                if isBoundaryMatch(range, in: text),
                   !spans.contains(where: { $0.overlaps(span) }) {
                    spans.append(span)
                }

                searchStart = range.upperBound
            }
        }

        return spans.sorted { $0.range.lowerBound < $1.range.lowerBound }
    }

    private func isBoundaryMatch(_ range: Range<String.Index>, in text: String) -> Bool {
        let before = range.lowerBound > text.startIndex ? text[text.index(before: range.lowerBound)] : nil
        return isBoundaryCharacter(before) && canEndBefore(range.upperBound, in: text)
    }

    private func isBoundaryCharacter(_ character: Character?) -> Bool {
        guard let character else {
            return true
        }

        return !character.isLetter && !character.isNumber
    }

    private func canEndBefore(_ index: String.Index, in text: String) -> Bool {
        guard index < text.endIndex else {
            return true
        }

        if KoreanParticle.knownParticles.contains(where: { text[index...].hasPrefix($0) }) {
            return true
        }

        let character = text[index]
        return !character.isLetter && !character.isNumber
    }
}
