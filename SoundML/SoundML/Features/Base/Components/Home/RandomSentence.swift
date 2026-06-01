//
//  RandomSentence.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct RandomSentence: View {
    let sentence: String
    let term: String
    var processedText: AttributedString {
        var container = AttributeContainer()
        container.font = .custom("Pretendard-SemiBold", size: 24)
        container.foregroundColor = Color.black
        var attributedString = AttributedString(sentence, attributes: container)
        if let range = attributedString.range(of: term) {
            attributedString[range].backgroundColor = Color("BG#2")
            attributedString[range].foregroundColor = .white
        }
        return attributedString
    }
    var body: some View {
        Text(processedText)
            .frame(height: 34)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
