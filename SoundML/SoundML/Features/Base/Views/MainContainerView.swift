//
//  MainContainerView.swift
//  SoundML
//
//  Created by 하진엽 on 6/1/26.
//

import SwiftUI // 하단 프리뷰에 반복 작동을 위해 데이터를 리셋하는 코드를 넣어두었습니다!

struct MainContainerView: View {
    @AppStorage("is_onboarding_completed") private var isOnboardingCompleted: Bool = false
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if isOnboardingCompleted {
                HomeView()
                    .transition(.opacity)
            } else {
                OnboardingView(isOnboardingCompleted: $isOnboardingCompleted)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isOnboardingCompleted)
    }
}

#Preview {
    MainContainerView()
        .onAppear {
            UserDefaults.standard.removeObject(forKey: "is_onboarding_completed")
            UserDefaults.standard.removeObject(forKey: "user_nickname")
            UserDefaults.standard.removeObject(forKey: "user_job")
        }
}
