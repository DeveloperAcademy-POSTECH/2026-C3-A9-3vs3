//
//  TabBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct TabBar: View {
    var body: some View {
        ZStack(alignment: .leading){
            Circle()
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
            HStack(alignment: .center, spacing: 12){
                Image("Home")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.black)
                    .padding(.all, 12)
                Image("Mic")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
                    .padding(.all, 12)
                Image("Book")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
                    .padding(.all, 12)
            }
        }
        .padding(.all, 12)
        .background{
            RoundedRectangle(cornerRadius: 100)
                .foregroundStyle(Color("BG#2"))
        }
    }
}

#Preview {
    TabBar()
}
