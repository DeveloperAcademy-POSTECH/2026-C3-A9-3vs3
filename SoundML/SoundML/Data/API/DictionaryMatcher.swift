//
//  DictionaryMatcher.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct DictionaryMatcher: DictionaryMatching {
    private let words: [PangyoWordDTO]

    init(words: [PangyoWordDTO] = PangyoDataManager.loadPangyoWords()) {
        self.words = words
    }

    func match(in text: String, excluding preservedSpans: [TextSpan]) -> [DictionaryTermMatch] {
        var candidates: [DictionaryTermMatch] = []

        for word in words {
            for alias in word.aliases where !alias.isEmpty {
                let pattern = whitespaceTolerantPattern(for: alias)
                var searchStart = text.startIndex

                while searchStart < text.endIndex,
                      let range = text.range(of: pattern, options: [.regularExpression, .caseInsensitive, .diacriticInsensitive], range: searchStart..<text.endIndex) {
                    if isBoundaryMatch(range, in: text),
                       !preservedSpans.contains(where: { $0.overlaps(range) }) {
                        candidates.append(DictionaryTermMatch(word: word, alias: String(text[range]), aliasRange: range))
                    }

                    searchStart = range.upperBound
                }
            }
        }

        return selectNonOverlappingMatches(from: candidates)
    }

    private func selectNonOverlappingMatches(from candidates: [DictionaryTermMatch]) -> [DictionaryTermMatch] {
        let sortedCandidates = candidates.sorted {
            if $0.aliasRange.lowerBound == $1.aliasRange.lowerBound {
                return $0.alias.count > $1.alias.count
            }

            return $0.aliasRange.lowerBound < $1.aliasRange.lowerBound
        }

        return sortedCandidates.reduce(into: [DictionaryTermMatch]()) { selected, candidate in
            guard !selected.contains(where: { $0.aliasRange.overlaps(candidate.aliasRange) }) else {
                return
            }

            selected.append(candidate)
        }
    }

    private func whitespaceTolerantPattern(for alias: String) -> String {
        alias.map { character in
            NSRegularExpression.escapedPattern(for: String(character))
        }.joined(separator: "\\s*")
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
