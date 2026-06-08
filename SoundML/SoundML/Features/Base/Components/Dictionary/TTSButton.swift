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
                .frame(width: 20, height: 20)
                .foregroundStyle(.white)
                .padding(.all, 10)
                .background{
                    Circle()
                        .foregroundStyle(.black)
                }
        }
        .buttonStyle(.plain)
    }
}
