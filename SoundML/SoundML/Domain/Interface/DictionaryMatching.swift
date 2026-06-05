//
//  DictionaryMatching.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

protocol DictionaryMatching {
    func match(in text: String, excluding preservedSpans: [TextSpan]) -> [DictionaryTermMatch]
}
