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
    @StateObject private var speechViewModel = SpeechViewModel()
    
    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            if isOnboardingCompleted {
                NavigationStack {
                    ZStack(alignment: .bottom) {
                        micBackground

                        selectedContent
                            .id(selectedTab)
                            .transition(.opacity)

                        CustomTabBar(
                            selectedTab: $selectedTab,
                            isRecording: speechViewModel.isRecording,
                            toggleRecognition: {
                                speechViewModel.toggleRecognition()
                            },
                            stopRecognition: {
                                speechViewModel.stopRecognition()
                            }
                        )
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .animation(.easeInOut(duration: 0.25), value: selectedTab)
                }
                .transition(.opacity)
            } else {
                OnboardingView(isOnboardingCompleted: $isOnboardingCompleted)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isOnboardingCompleted)
    }

    private var micBackground: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                ZStack {
                    Circle()
                        .fill(Color.BG_2)
                        .frame(width: 50, height: 50)
                        .scaleEffect(selectedTab == 1 ? (geometry.size.height / 10) : 0.001)
                        .position(x: geometry.size.width / 2, y: (geometry.size.height / 2) - 70)
                }
                .frame(height: geometry.size.height / 2)
                .clipped()
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .bottom)
        }
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var selectedContent: some View {
        switch selectedTab {
        case 0:
            HomeView()
        case 1:
            MicView(viewModel: speechViewModel)
        case 2:
            EmptyView()
        default:
            HomeView()
        }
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
