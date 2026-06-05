//
//  HomeBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct HomeBar: View {
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Image("AppLogo")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 48, height: 24)
                .foregroundStyle(.black)
            HStack(alignment: .center, spacing: 8) {
                Image("Search")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color("Gray#1"))
                Text("'애자일'이 뭔가요?")
                    .pretendard(.medium, size: 16)
                    .foregroundStyle(Color("Gray#1"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay{
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color("Stroke"), lineWidth: 1)
            }
            NavigationLink(destination: SettingView().navigationBarBackButtonHidden(true)) {
                Image("Settings")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color("Gray#1"))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 70)
        .frame(height: 116)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HomeBar()
}
