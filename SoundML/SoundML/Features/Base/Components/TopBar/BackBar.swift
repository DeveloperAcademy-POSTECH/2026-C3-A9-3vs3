//
//  BackBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct BackBar: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Button(action: {
            dismiss()
        }) {
            Image("ArrowLeft")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 24, height: 24)
                .foregroundStyle(.black)
                .padding(.horizontal, 24)
        }
        .buttonStyle(.plain)
        .padding(.top, 70)
        .frame(height: 116)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    BackBar()
}
