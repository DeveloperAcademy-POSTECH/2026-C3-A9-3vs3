//
//  Definition.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct Definition: View {
    let index: Int
    let definition: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(index)")
                .pretendard(.medium, size: 18)
                .foregroundStyle(Color("Gray#1"))
                .frame(width: 16, alignment: .leading)
                .padding(.top, 1)

            Text(definition)
                .pretendard(.medium, size: 18)
                .foregroundStyle(.black)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
