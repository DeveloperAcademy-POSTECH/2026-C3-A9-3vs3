//
//  ParticlePolicy.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation
import NaturalLanguage

enum ParticleAction: Equatable {
    case keep
    case drop
    case replace(String)
}

struct ParticlePolicy {
    private let adverbDropParticles: Set<String> = [
        "으로", "로",
        "은", "는",
        "이", "가",
        "을", "를",
        "에", "에서",
        "도", "만",
        "하", "하게"
    ]

    private let adverbialEndings: [String] = [
        "게", "도록", "면서", "아서", "어서", "해서", "여서", "라서"
    ]

    private let particlePairs: [ParticlePair] = [
        ParticlePair(candidates: ["이", "가"], withFinalConsonant: "이", withoutFinalConsonant: "가"),
        ParticlePair(candidates: ["을", "를"], withFinalConsonant: "을", withoutFinalConsonant: "를"),
        ParticlePair(candidates: ["은", "는"], withFinalConsonant: "은", withoutFinalConsonant: "는"),
        ParticlePair(candidates: ["과", "와"], withFinalConsonant: "과", withoutFinalConsonant: "와"),
        ParticlePair(candidates: ["이랑", "랑"], withFinalConsonant: "이랑", withoutFinalConsonant: "랑"),
        ParticlePair(candidates: ["이나", "나"], withFinalConsonant: "이나", withoutFinalConsonant: "나"),
        ParticlePair(candidates: ["이라도", "라도"], withFinalConsonant: "이라도", withoutFinalConsonant: "라도"),
        ParticlePair(candidates: ["으로", "로"], withFinalConsonant: "으로", withoutFinalConsonant: "로", ignoreRieul: true),
        ParticlePair(candidates: ["으로부터", "로부터"], withFinalConsonant: "으로부터", withoutFinalConsonant: "로부터", ignoreRieul: true),
        ParticlePair(candidates: ["으로서", "로서"], withFinalConsonant: "으로서", withoutFinalConsonant: "로서", ignoreRieul: true),
        ParticlePair(candidates: ["으로써", "로써"], withFinalConsonant: "으로써", withoutFinalConsonant: "로써", ignoreRieul: true)
    ]

    func action(for particle: KoreanParticle, replacementText: String) -> ParticleAction {
        if shouldDropParticle(particle.text, after: replacementText) {
            return .drop
        }

        if let replacement = correctedParticle(for: particle.text, after: replacementText) {
            return .replace(replacement)
        }

        return .keep
    }

    private func shouldDropParticle(_ particle: String, after replacementText: String) -> Bool {
        guard adverbDropParticles.contains(particle) else {
            return false
        }

        return isAdverbialPhrase(replacementText)
    }

    private func isAdverbialPhrase(_ text: String) -> Bool {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedText.isEmpty else {
            return false
        }

        return isAdverbByNaturalLanguage(trimmedText) ||
        adverbialEndings.contains { trimmedText.hasSuffix($0) }
    }

    private func isAdverbByNaturalLanguage(_ text: String) -> Bool {
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = text

        var lastTag: NLTag?
        let range = text.startIndex..<text.endIndex

        tagger.enumerateTags(
            in: range,
            unit: .word,
            scheme: .lexicalClass,
            options: [.omitWhitespace, .omitPunctuation]
        ) { tag, _ in
            lastTag = tag
            return true
        }

        return lastTag == .adverb
    }

    private func correctedParticle(for particle: String, after replacementText: String) -> String? {
        guard let pair = particlePairs.first(where: { $0.candidates.contains(particle) }) else {
            return nil
        }

        let correctedParticle = pair.correctParticle(after: replacementText)
        return correctedParticle == particle ? nil : correctedParticle
    }
}

/// 받침 유무에 따라 하나의 조사쌍 중 자연스러운 조사를 고르는 범용 규칙
/// 예: 범위 + "을" -> 범위를, 방식 + "로" -> 방식으로
private struct ParticlePair {
    let candidates: Set<String>
    let withFinalConsonant: String
    let withoutFinalConsonant: String
    var ignoreRieul = false

    func correctParticle(after text: String) -> String {
        hasFinalConsonant(after: text) ? withFinalConsonant : withoutFinalConsonant
    }

    private func hasFinalConsonant(after text: String) -> Bool {
        guard let finalConsonantIndex = text.finalConsonantIndex else {
            return false
        }

        // ㄹ 받침 뒤에는 "으로"가 아니라 "로"를 씁니다. 예: 도구로, 일로
        return !ignoreRieul || finalConsonantIndex != HangulFinalConsonant.rieulIndex
    }
}

private enum HangulFinalConsonant {
    static let rieulIndex = 8
}

private extension String {
    /// 한글 완성형 유니코드 계산으로 마지막 글자의 종성 index를 구합니다.
    /// 종성이 없거나 마지막 글자가 한글 완성형이 아니면 nil을 반환
    var finalConsonantIndex: Int? {
        guard let scalar = trimmingCharacters(in: .whitespacesAndNewlines).unicodeScalars.last else {
            return nil
        }

        let hangulStart: UInt32 = 0xAC00
        let hangulEnd: UInt32 = 0xD7A3
        let scalarValue = scalar.value

        guard scalarValue >= hangulStart && scalarValue <= hangulEnd else {
            return nil
        }

        let index = Int((scalarValue - hangulStart) % 28)
        return index == 0 ? nil : index
    }
}
