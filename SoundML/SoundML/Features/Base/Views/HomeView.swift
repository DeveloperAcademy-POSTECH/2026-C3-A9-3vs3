//
//  HomeView.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct HomeView: View {
    @AppStorage("user_nickname") private var storedNickname: String = "바우와우"
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                Color.white
                    .ignoresSafeArea()
                VStack(alignment: .center, spacing: 16) {
                    VStack(alignment: .leading, spacing: 0) {
                        HomeBar()
                        HStack(alignment: .center, spacing: 0){
                            VStack(alignment: .leading, spacing: 0) {
                                Nickname(nickname: storedNickname)
                                RandomSentence(sentence: "오늘 할 일은 아삽으로", term: "아삽")
                            }
                            .padding(.leading, 8)
                            .frame(maxWidth: .infinity, alignment: .leading) // 문장 길이 제한 있을 것 같음..
                            Image("Character")
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 140, height: 140)
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        VStack(alignment: .leading, spacing: 24) {
                            RandomTerm(term: "아삽", engTerm: "As Soon As Possible", definition: "가능한 한 빨리 업무를 처리해야 하는 상황에서 사용")
                            VStack(alignment: .leading, spacing: 12){
                                Text("판교 사투리 번역기")
                                    .pretendard(.semibold, size: 20)
                                    .frame(height: 28)
                                    .foregroundStyle(.black)
                                    .padding(.horizontal, 8)
                                Translator()
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    TabBar()
                        .padding(.bottom, 34)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .ignoresSafeArea()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .navigationBarBackButtonHidden(true)
        }
    }
}

#Preview {
    HomeView()
}
