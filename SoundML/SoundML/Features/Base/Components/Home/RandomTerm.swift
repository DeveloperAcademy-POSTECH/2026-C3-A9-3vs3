//
//  RandomTerm.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct RandomTerm: View {
    let term: String
    let engTerm: String
    let definition: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 8) {
                Text(term)
                    .pretendard(.semibold, size: 18)
                    .frame(height: 25)
                    .foregroundStyle(.black)
                Text(engTerm)
                    .pretendard(.medium, size: 16)
                    .frame(height: 22)
                    .foregroundStyle(Color("Gray#1"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(definition)
                .pretendard(.medium, size: 16)
                .frame(height: 22)
                .foregroundStyle(Color("Gray#2"))
                .lineLimit(1)
        }
        .padding(.all, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background{
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(Color("BG#1"))
        }
    }
}
