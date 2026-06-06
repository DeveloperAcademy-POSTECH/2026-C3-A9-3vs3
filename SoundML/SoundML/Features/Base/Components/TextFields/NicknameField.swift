//
//  NicknameField.swift
//  SoundML
//
//  Created by 하진엽 on 5/30/26.
//

import SwiftUI

struct NicknameField: View {
    @Binding var text: String
    
    var body: some View {
        TextField(
            "",
            text: $text,
            prompt: Text("닉네임을 입력해주세요.")
                .font(.custom("Pretendard-Medium", size: 16))
                .foregroundStyle(Color("Gray#1"))
        )
        .submitLabel(.done)
        .foregroundStyle(.black)
        .pretendard(.medium, size: 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.all, 16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color("Stroke"), lineWidth: 1)
        }
    }
}
