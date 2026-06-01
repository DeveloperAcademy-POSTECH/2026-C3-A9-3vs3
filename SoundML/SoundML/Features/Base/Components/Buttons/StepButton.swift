//
//  StepButton.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct StepButton: View {
    let title: String
    let isEnabled: Bool
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: {if isEnabled {action()}}) {
            Text(title)
                .pretendard(.medium, size: 16)
                .foregroundColor(isEnabled ? .white : Color("Gray#1"))
                .frame(height: 22)
                .padding(.all, 16)
        }
        .frame(maxWidth: .infinity)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(isEnabled ? Color("BG#2") : Color("BG#1"))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}
