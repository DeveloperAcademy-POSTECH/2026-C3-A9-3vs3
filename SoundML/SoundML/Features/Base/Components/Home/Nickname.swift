//
//  Nickname.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct Nickname: View {
    let nickname: String
    var body: some View {
        HStack(alignment: .center, spacing: 4){
            Text(nickname)
                .pretendard(.semibold, size: 24)
                .frame(height: 34)
                .foregroundStyle(.black)
            Text("님")
                .pretendard(.semibold, size: 24)
                .frame(height: 34)
                .foregroundStyle(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
