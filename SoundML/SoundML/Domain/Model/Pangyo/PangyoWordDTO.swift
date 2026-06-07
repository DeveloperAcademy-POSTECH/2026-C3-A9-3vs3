//
//  PangyoWordDTO.swift
//  SoundML
//
//  Created by 한민주 on 5/29/26.
//

import Foundation

struct PangyoWordDTO: Decodable, Identifiable, Hashable {
    let id: Int
    let word: String
    let englishWord: String
    let replacementWord: String
    let initialConsonant: String
    let meanings: [String]
    let aliases: [String]
    let examples: String
    let dailySentence: String
}
