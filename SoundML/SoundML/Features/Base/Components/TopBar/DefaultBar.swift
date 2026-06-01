//
//  DefaultBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct DefaultBar: View {
    var body: some View {
        Image("AppLogo")
            .renderingMode(.template)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: 48, height: 24)
            .foregroundStyle(.black)
            .padding(.horizontal, 24)
            .padding(.top, 70)
            .frame(height: 116)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    DefaultBar()
}
