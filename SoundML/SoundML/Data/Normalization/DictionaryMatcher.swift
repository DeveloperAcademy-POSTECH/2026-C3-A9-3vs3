//
//  DictionaryMatcher.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct DictionaryMatcher: DictionaryMatching {
    private let dataManager: PangyoDataManager?
    private let injectedWords: [PangyoWordDTO]?
    private let predicateSuffixPrefixes = [
        "하", "해", "했", "한", "할", "함", "합",
        "되", "돼", "됐", "된", "될", "됨", "됩"
    ]

    init(dataManager: PangyoDataManager = .shared) {
        self.dataManager = dataManager
        self.injectedWords = nil
    }

    init(words: [PangyoWordDTO]) {
        self.dataManager = nil
        self.injectedWords = words
    }

    func match(in text: String, excluding preservedSpans: [TextSpan]) -> [DictionaryTermMatch] {
        var candidates: [DictionaryTermMatch] = []

        for word in dictionaryWords {
            for alias in matchableTerms(for: word) {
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

    private var dictionaryWords: [PangyoWordDTO] {
        injectedWords ?? dataManager?.pangyoWords ?? []
    }

    private func matchableTerms(for word: PangyoWordDTO) -> [String] {
        var seenTerms = Set<String>()

        return ([word.word, word.englishWord] + word.aliases).filter { term in
            let normalizedTerm = term.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalizedTerm.isEmpty,
                  !seenTerms.contains(normalizedTerm.lowercased()) else {
                return false
            }

            seenTerms.insert(normalizedTerm.lowercased())
            return true
        }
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

        if predicateSuffixPrefixes.contains(where: { text[index...].hasPrefix($0) }) {
            return true
        }

        let character = text[index]
        return !character.isLetter && !character.isNumber
    }
}
