//
//  DefaultPangyoWords.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

enum DefaultPangyoWords {
    static let words: [PangyoWordDTO] = [
        PangyoWordDTO(
            id: 1,
            word: "아삽",
            englishWord: "ASAP",
            replacementWord: "가능한 빨리",
            initialConsonant: "ㅇ",
            meanings: ["가급적 빨리"],
            aliases: ["asap", "ASAP", "Asap", "아삽", "에이셉"],
            examples: "오늘 할 일은 아삽으로 처리해 주세요.",
            dailySentence: "오늘 할 일은 아삽으로 처리해요."
        )
    ]
}
