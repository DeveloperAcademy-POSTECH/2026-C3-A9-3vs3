//
//  DefinitionView.swift
//  SoundML
//
//  Created by 하진엽 on 6/5/26.
//

import SwiftUI

struct DefinitionView: View {
    
    let data: PangyoTerm
    
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 36) {
                VStack(alignment: .leading, spacing: 24) {
                    BackBar()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center, spacing: 16) {
                            Text(data.term)
                                .pretendard(.semibold, size: 48)
                                .frame(height: 67)
                                .foregroundStyle(.black)
                            
                            TTSButton()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(data.engTerm)
                            .pretendard(.medium, size: 20)
                            .frame(height: 28)
                            .foregroundStyle(Color("Gray#1"))
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Definition(index: 1, definition: data.definition)
                        .padding(.horizontal, 24)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Example(example: "실제 사용 예시 데이터는 추후 개발자 컴포넌트 바인딩 단계에서 업데이트될 예정입니다.")
                    .padding(.horizontal, 16)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .ignoresSafeArea()
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    DefinitionView(data: PangyoTerm(
        term: "씨레벨",
        engTerm: "C-Level",
        definition: "기업의 최고 경영진. 전략적인 의사결정을 내리고 기업의 방향성을 정하는 중요한 역할"
    ))
}
