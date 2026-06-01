//
//  MainContainerView.swift
//  SoundML
//
//  Created by 하진엽 on 6/1/26.
//

import SwiftUI

struct MainContainerView: View {
    @AppStorage("is_onboarding_completed") private var isOnboardingCompleted: Bool = false
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if isOnboardingCompleted {
                CustomTabBar()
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
