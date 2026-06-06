//
//  DictionaryTermMatch.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct DictionaryTermMatch {
    let word: PangyoWordDTO
    let alias: String
    let aliasRange: Range<String.Index>
    var particle: KoreanParticle?

    var replacementText: String {
        word.replacementWord
    }
}
