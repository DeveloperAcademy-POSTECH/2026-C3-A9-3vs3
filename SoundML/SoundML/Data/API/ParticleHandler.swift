//
//  ParticleHandler.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct ParticleHandler: ParticleHandling {
    private let policy: ParticlePolicy

    init(policy: ParticlePolicy = ParticlePolicy()) {
        self.policy = policy
    }

    func applyParticles(to matches: [DictionaryTermMatch], in text: String) -> [DictionaryTermMatch] {
        matches.map { match in
            var nextMatch = match
            nextMatch.particle = detectParticle(after: match.aliasRange, in: text)
            return nextMatch
        }
    }

    func particleAction(for particle: KoreanParticle, replacementText: String) -> ParticleAction {
        policy.action(for: particle, replacementText: replacementText)
    }

    private func detectParticle(after range: Range<String.Index>, in text: String) -> KoreanParticle? {
        guard range.upperBound < text.endIndex else {
            return nil
        }

        for particle in KoreanParticle.knownParticles where text[range.upperBound...].hasPrefix(particle) {
            let upperBound = text.index(range.upperBound, offsetBy: particle.count)
            return KoreanParticle(text: particle, range: range.upperBound..<upperBound)
        }

        return nil
    }
}
