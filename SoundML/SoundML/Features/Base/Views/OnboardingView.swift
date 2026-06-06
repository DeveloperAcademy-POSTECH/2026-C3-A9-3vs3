//
//  OnboardingView.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingCompleted: Bool
    @AppStorage(AppStorageKey.nickname) private var nickname: String = ""
    @AppStorage(AppStorageKey.selectedDomain) private var selectedJob: String = "없음"
    @FocusState private var isNicknameFocused: Bool
    let buttonTitles = ["없음", "기획 및 비즈니스", "디자인", "개발", "마케팅 및 그로스", "관리 및 서포트", "기타"]
    var isFormValid: Bool {
            let isNicknameEntered = !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            let isJobSelected = !selectedJob.isEmpty
            return isNicknameEntered && isJobSelected
        }
    var body: some View {
        ZStack(alignment: .top){
            Color.white
                .ignoresSafeArea()
                .onTapGesture {
                    isNicknameFocused = false
                }
            VStack(alignment: .leading){
                VStack(alignment: .leading, spacing: 24){
                    DefaultBar()
                    VStack(alignment: .leading, spacing: 36){
                        VStack(alignment: .leading, spacing: 12){
                            Text("만나서 반가워요!\n간단한 정보를 알려주세요")
                                .pretendard(.semibold, size: 24)
                                .frame(height: 68)
                                .foregroundStyle(.black)
                            Text("홈화면에서 개인화된 서비스를 제공해드릴게요")
                                .pretendard(.medium, size: 16)
                                .frame(height: 22)
                                .foregroundStyle(Color("Gray#1"))
                        }
                        .padding(.horizontal, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        VStack(alignment: .leading, spacing: 12){
                            Text("닉네임(칭호)")
                                .pretendard(.semibold, size: 18)
                                .frame(height: 25)
                                .foregroundStyle(.black)
                                .padding(.horizontal, 8)
                            NicknameField(text: $nickname)
                                .focused($isNicknameFocused)
                                .onSubmit {
                                    isNicknameFocused = false
                                }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        VStack(alignment: .leading, spacing: 24){
                            VStack(alignment: .leading, spacing: 4){
                                Text("직업 및 신분")
                                    .pretendard(.semibold, size: 18)
                                    .frame(height: 25)
                                    .foregroundStyle(.black)
                                Text("가장 가까운 한 가지를 선택해주세요")
                                    .pretendard(.medium, size: 16)
                                    .frame(height: 22)
                                    .foregroundStyle(Color("Gray#1"))
                            }
                            .padding(.horizontal, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            FlowLayout(spacing: 12) {
                                ForEach(buttonTitles, id: \.self) {title in
                                    LargeButton(
                                        title: title,
                                        isSelected: selectedJob == title,
                                        action: { selectedJob = title }
                                    )
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer()
                StepButton(title: "시작하기", isEnabled: isFormValid) {
                    Task {
                        _ = await LocalNotificationCenter.shared.scheduleDailyLearningNotification()
                        isOnboardingCompleted = true
                    }
                }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 34)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .ignoresSafeArea()
        }
    }
}

#Preview {
    OnboardingView(isOnboardingCompleted: .constant(false))
}
