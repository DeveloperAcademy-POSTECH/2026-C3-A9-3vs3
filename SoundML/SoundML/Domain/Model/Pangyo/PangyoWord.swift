//
//  PangyoWord.swift
//  SoundML
//
//  Created by 한민주 on 5/29/26.
//

import Foundation

struct PangyoWord: Decodable, Identifiable, Hashable {
    let id: Int
    let word: String
    let englishWord: String
    let initialConsonant: String
    let meanings: [String]
    let aliases: [String]
    let examples: String
}
