//
//  MainContainerView.swift
//  SoundML
//
//  Created by 하진엽 on 6/1/26.
//

import SwiftUI

struct MainContainerView: View {
    @AppStorage("is_onboarding_completed") private var isOnboardingCompleted: Bool = false
    @State private var selectedTab = 0
    @Namespace private var containerNamespace

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            if isOnboardingCompleted {
                
                NavigationStack {
                    ZStack(alignment: .bottom) {
                        ZStack {
                            if selectedTab == 0 {
                                HomeView()
                            } else if selectedTab == 1 {
                                SpeechView(namespace: containerNamespace)
                            } else if selectedTab == 2 {
                                DictionaryView()
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

                        TabBar(selectedTab: $selectedTab, namespace: containerNamespace)
                            .padding(.bottom, 34)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .transition(.opacity)
                    .animation(.easeInOut(duration: 0.25), value: selectedTab)
                    .ignoresSafeArea()
                }
                
            } else {
                OnboardingView(isOnboardingCompleted: $isOnboardingCompleted)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
