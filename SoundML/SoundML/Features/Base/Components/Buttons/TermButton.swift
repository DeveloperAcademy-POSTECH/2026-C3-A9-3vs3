//
//  TermButton.swift
//  SoundML
//
//  Created by 하진엽 on 5/30/26.
//

import SwiftUI

struct TermButton: View {
    
    let title: String
    
    var body: some View {
        
        Text(title)
            .pretendard(.medium, size: 16)
            .foregroundStyle(.white)
            .frame(height: 22)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                RoundedRectangle(cornerRadius: 100)
                    .fill(Color("Gray#3"))
            }
        
    }
}
