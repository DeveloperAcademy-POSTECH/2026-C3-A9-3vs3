//
//  TextPreprocessor.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct TextPreprocessor: TextPreprocessing {
    func preprocess(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "\\s+([,.!?])", with: "$1", options: .regularExpression)
            .replacingOccurrences(of: "([,.!?])([^\\s,.!?])", with: "$1 $2", options: .regularExpression)
    }
}
