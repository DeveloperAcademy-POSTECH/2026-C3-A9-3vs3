//
//  LargeButton.swift
//  SoundML
//
//  Created by 하진엽 on 5/30/26.
//

import SwiftUI

struct LargeButton: View {
    
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .pretendard(.medium, size: 16)
                .foregroundStyle(isSelected ? .white : Color("Gray#1"))
                .frame(height: 22)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background {
                    RoundedRectangle(cornerRadius: 100)
                        .fill(isSelected ? .black : .clear)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 100)
                        .strokeBorder(Color("Stroke"), lineWidth: isSelected ? 0 : 1)
                }
        }
        .buttonStyle(.plain)
    }
}
