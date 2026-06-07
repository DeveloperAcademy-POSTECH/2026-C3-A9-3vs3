//
//  SearchTermButton.swift
//  SoundML
//
//  Created by 하진엽 on 5/30/26.
//

import SwiftUI

struct SearchTermButton: View {
    let title: String
    var onSelect: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 8) {
            Button {
                onSelect?()
            } label: {
                Text(title)
                    .pretendard(.medium, size: 16)
                    .foregroundStyle(.white)
                    .frame(height: 22)
            }
            .buttonStyle(.plain)
            .disabled(onSelect == nil)

            Button {
                onDelete?()
            } label: {
                Image("X")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 16, height: 16)
                    .foregroundStyle(Color("Gray#1"))
            }
            .buttonStyle(.plain)
            .disabled(onDelete == nil)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background {
            RoundedRectangle(cornerRadius: 100)
                .fill(Color("Gray#3"))
        }
    }
}
