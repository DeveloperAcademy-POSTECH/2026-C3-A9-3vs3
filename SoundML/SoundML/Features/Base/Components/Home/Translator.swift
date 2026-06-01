//
//  Translator.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct Translator: View {
    var body: some View {
        VStack(alignment: .leading){
            VStack(alignment: .leading, spacing: 12){
                HStack(alignment: .center){
                    Text("판교 사투리")
                        .pretendard(.medium, size: 14)
                        .foregroundStyle(Color("Gray#1"))
                        .frame(height: 20)
                    Spacer()
                    Image("X")
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Color("Gray#1"))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("애자일하고 린하게 진행하기로 한 프로젝트")
                    .pretendard(.medium, size: 20)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(3)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
            VStack(alignment: .leading, spacing: 12){
                Text("판교 사투리")
                    .pretendard(.medium, size: 14)
                    .foregroundStyle(Color("Gray#1"))
                    .frame(height: 20)
                Text("유연하고 빠릿빠릿하게 진행하기로 한 프로젝트")
                    .pretendard(.medium, size: 20)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(3)
                Spacer()
                HStack(alignment: .center, spacing: 8){
                    TermButton(title: "애자일")
                    TermButton(title: "린")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.all, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 194)
            .background{
                RoundedRectangle(cornerRadius: 16)
                    .foregroundStyle(Color("BG#2"))
            }
        }
        .padding(.top, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background{
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(Color("BG#1"))
        }
    }
}

#Preview {
    Translator()
}
