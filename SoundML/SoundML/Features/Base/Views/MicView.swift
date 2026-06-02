//
//  MicView.swift
//  SoundML
//
//  Created by Chris on 6/1/26.
//

import SwiftUI

struct MicView: View {
    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text("판교 사투리")
                    .pretendard(.medium, size: 18)
                    .foregroundStyle(Color("Gray#1"))
                Text("애자일하고 린하게 진행")
                    .pretendard(.medium, size: 24)
                    .foregroundStyle(.black)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            .padding(.top, 82)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("일상어")
                    .pretendard(.medium, size: 18)
                    .foregroundColor(Color("Gray#1"))
                Text("유연하고 빠릿빠릿하게 진행")
                    .pretendard(.medium, size: 24)
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .frame(minHeight: 24 * 1.4 * 3, alignment: .topLeading)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 8) {
                    TermButton(title: "애자일")
                    TermButton(title: "린")
                }
                .padding(.top, 12)
                Spacer()
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.bottom, 120)
        }
        .background(Color.clear)
        .ignoresSafeArea()
    }
}
#Preview {
    MicView()
}
