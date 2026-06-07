//
//  TermIndicator.swift
//  SoundML
//
//  Created by 하진엽 on 6/7/26.
//

import SwiftUI

struct TermIndicator: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("ㄱ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㄴ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㄷ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㄹ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅁ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅂ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅅ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅇ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅈ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅊ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅋ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅌ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅍ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
            Text("ㅎ")
                .pretendard(.medium, size: 10)
                .frame(height: 14)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
        .background(Color("Gray#3"))
        .cornerRadius(100)
    }
}

#Preview {
    TermIndicator()
}
