//
//  TTSButton.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct TTSButton: View {
    var action: () -> Void = { }
    var body: some View {
        Button(action: action){
            Image("Volume")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 24, height: 24)
                .foregroundStyle(.white)
                .padding(.all, 12)
                .background{
                    Circle()
                        .foregroundStyle(.black)
                }
        }
        .buttonStyle(.plain)
    }
}
