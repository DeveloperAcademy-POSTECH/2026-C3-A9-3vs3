//
//  Toggle.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct Toggle: View {
    @Binding var isOn: Bool
        var body: some View {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isOn.toggle()
                }
            } label: {
                ZStack(alignment: isOn ? .trailing : .leading) {
                    RoundedRectangle(cornerRadius: 100)
                        .foregroundStyle(isOn ? Color("BG#2") : Color("BG#1"))
                        .frame(width: 44, height: 28)
                    Circle()
                        .foregroundStyle(.white)
                        .frame(width: 24, height: 24)
                        .padding(.all, 2)
                }
            }
            .buttonStyle(.plain)
        }
}
