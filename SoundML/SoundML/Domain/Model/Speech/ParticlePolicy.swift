//
//  ParticlePolicy.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

enum ParticleAction: Equatable {
    case keep
    case drop
    case replace(String)
}

struct ParticlePolicy {
    var dropParticles: Set<String> = []
    var replacementParticles: [String: String] = [:]

    func action(for particle: KoreanParticle) -> ParticleAction {
        if let replacement = replacementParticles[particle.text] {
            return .replace(replacement)
        }

        if dropParticles.contains(particle.text) {
            return .drop
        }

        return .keep
    }
}
