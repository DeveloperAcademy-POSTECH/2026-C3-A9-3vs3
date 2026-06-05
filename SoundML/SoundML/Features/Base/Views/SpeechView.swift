//
//  SpeechView.swift
//  SoundML
//
//  Created by 하진엽 on 6/4/26.
//

import SwiftUI

struct SpeechView: View {

    let namespace: Namespace.ID
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            VStack(alignment: .leading, spacing: 12) {
                Text("판교 사투리")
                    .pretendard(.medium, size: 18)
                    .frame(height: 25)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(Color("Gray#1"))
                Text("애자일하고 린하게 진행")
                    .pretendard(.medium, size: 24)
                    .frame(height: 102, alignment: .topLeading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(.black)
                    .lineLimit(3)
            }
            .padding(.all, 24)
            .padding(.top, 62)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("일상어")
                        .pretendard(.medium, size: 18)
                        .frame(height: 25)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Color("Gray#1"))
                    Text("유연하고 빠릿빠릿하게 진행")
                        .pretendard(.medium, size: 24)
                        .frame(height: 102, alignment: .topLeading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.white)
                        .lineLimit(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack {
                    TermButton(title: "애자일")
                    TermButton(title: "린")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.all, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background {
                Color("BG#2")
                    .matchedGeometryEffect(id: "tabBarBackground", in: namespace)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
