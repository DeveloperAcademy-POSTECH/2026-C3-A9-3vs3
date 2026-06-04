//
//  Example.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct Example: View {
    let example: String

    var body: some View {
        Text(example)
            .pretendard(.medium, size: 16)
            .foregroundStyle(Color("Gray#2"))
            .lineSpacing(4)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.all, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .foregroundStyle(Color("BG#1"))
            }
    }
}
