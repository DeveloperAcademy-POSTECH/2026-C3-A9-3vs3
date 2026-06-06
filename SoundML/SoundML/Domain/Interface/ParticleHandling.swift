//
//  ParticleHandling.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

protocol ParticleHandling {
    func applyParticles(to matches: [DictionaryTermMatch], in text: String) -> [DictionaryTermMatch]
    func particleAction(for particle: KoreanParticle, replacementText: String) -> ParticleAction
}
