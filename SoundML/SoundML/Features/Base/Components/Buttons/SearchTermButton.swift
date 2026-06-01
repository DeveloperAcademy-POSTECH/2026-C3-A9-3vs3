//
//  SearchTermButton.swift
//  SoundML
//
//  Created by 하진엽 on 5/30/26.
//

import SwiftUI

struct SearchTermButton: View {
    
    let title: String
    
    var body: some View {
        
        HStack{
            Text(title)
                .pretendard(.medium, size: 16)
                .foregroundStyle(.black)
                .frame(height: 22)
            Image("X")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 16, height: 16)
                .foregroundStyle(Color("Gray#1"))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background {
            RoundedRectangle(cornerRadius: 100)
                .fill(Color("BG#1"))
        }
    }
}
