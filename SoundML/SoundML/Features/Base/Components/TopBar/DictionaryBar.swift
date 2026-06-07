//
//  DictionaryBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct DictionaryBar: View {
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Image("AppLogo")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 48, height: 24)
                .foregroundStyle(.white)
            Text("판교사전")
                .pretendard(.semibold, size: 24)
                .frame(height: 34)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 24)
        .padding(.top, 70)
        .frame(height: 116)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    DictionaryBar()
}
