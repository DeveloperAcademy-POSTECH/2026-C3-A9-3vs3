//
//  MainContainerView.swift
//  SoundML
//
//  Created by 하진엽 on 6/1/26.
//

import SwiftUI

struct MainContainerView: View {
    @AppStorage(AppStorageKey.hasCompletedOnboarding) private var isOnboardingCompleted: Bool = false
    @AppStorage(AppStorageKey.isNotificationEnabled) private var isNotificationEnabled: Bool = true
    @State private var selectedTab = 0
    @State private var shouldFocusDictionarySearch = false
    @Namespace private var containerNamespace
    @StateObject private var speechViewModel = SpeechViewModel()

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()
            
            if isOnboardingCompleted {
                
                NavigationStack {
                    ZStack(alignment: .bottom) {
                        ZStack {
                            if selectedTab == 0 {
                                HomeView {
                                    shouldFocusDictionarySearch = true
                                    selectedTab = 2
                                }
                            } else if selectedTab == 1 {
                                SpeechView(namespace: containerNamespace, viewModel: speechViewModel)
                            } else if selectedTab == 2 {
                                DictionaryView(
                                    shouldFocusSearch: $shouldFocusDictionarySearch
                                )
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)

                        TabBar(
                            selectedTab: $selectedTab,
                            namespace: containerNamespace,
                            isRecording: speechViewModel.isRecording,
                            isRecognitionTransitioning: speechViewModel.isRecognitionTransitioning,
                            audioLevel: speechViewModel.audioLevel,
                            toggleRecognition: {
                                speechViewModel.toggleRecognition()
                            },
                            stopRecognition: {
                                speechViewModel.stopRecognition()
                            }
                        )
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
        .task {
            guard isOnboardingCompleted, isNotificationEnabled else {
                return
            }

            _ = await LocalNotificationCenter.shared.refreshDailyLearningNotificationIfNeeded()
        }
    }
}

#Preview {
    MainContainerView()
        .onAppear {
            UserDefaults.standard.removeObject(forKey: AppStorageKey.hasCompletedOnboarding)
            UserDefaults.standard.removeObject(forKey: AppStorageKey.nickname)
            UserDefaults.standard.removeObject(forKey: AppStorageKey.selectedDomain)
        }
}
