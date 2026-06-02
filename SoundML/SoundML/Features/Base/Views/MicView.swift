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
            // 상단 영역 (흰색 배경)
            VStack(alignment: .leading) {
                Text("상단 텍스트 영역")
                    .font(.system(size: 24, weight: .bold)) // 직관적이고 깔끔한 타이포그래피 적용
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // 하단 영역 (검은색 원과 겹치는 영역)
            VStack(alignment: .leading) {
                Text("하단 텍스트 영역")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // 하단 탭바 UI에 텍스트가 가려지지 않도록 패딩 추가
            .padding(.bottom, 120)
        }
        // 부모 뷰(CustomTabBar)의 흰색/검은색 배경이 투과되어 보이도록 투명 처리
        .background(Color.clear)
        .ignoresSafeArea()
    }
}

#Preview {
    MicView()
        .background(Color.gray) // 프리뷰 확인용 임시 배경
}
