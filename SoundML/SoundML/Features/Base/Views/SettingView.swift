//
//  SettingView.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct SettingView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(AppStorageKey.nickname) private var storedNickname: String = ""
    @AppStorage(AppStorageKey.selectedDomain) private var storedJob: String = "없음"
    @AppStorage(AppStorageKey.isNotificationEnabled) private var storedNotification: Bool = true
    @AppStorage(AppStorageKey.homeAnimationName) private var storedAnimationName: String = ""
    @AppStorage(AppStorageKey.homeAnimationDate) private var storedAnimationDate: String = ""
    @State private var nickname: String = ""
    @State private var selectedJob: String = ""
    @State private var isNotificationOn = true
    @FocusState private var isNicknameFocused: Bool
    let buttonTitles = ["없음", "기획 및 비즈니스", "디자인", "개발", "마케팅 및 그로스", "관리 및 서포트", "기타"]
    var isFormValid: Bool {
        let isNicknameNotEmpty = !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let isJobSelected = !selectedJob.isEmpty
        let isNicknameChanged = (nickname != storedNickname)
        let isJobChanged = (selectedJob != storedJob)
        let isNotificationChanged = (isNotificationOn != storedNotification)
        return isNicknameNotEmpty && isJobSelected && (isNicknameChanged || isJobChanged || isNotificationChanged)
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
                    BackBar()
                    VStack(alignment: .leading, spacing: 36){
                        Text("설정")
                            .pretendard(.semibold, size: 24)
                            .frame(height: 34)
                            .foregroundStyle(.black)
                            .padding(.horizontal, 8)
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
                        HStack(alignment: .center, spacing: 0){
                            VStack(alignment: .leading, spacing: 4){
                                Text("알림 서비스")
                                    .pretendard(.semibold, size: 18)
                                    .frame(height: 25)
                                    .foregroundStyle(.black)
                                Text("하루 한 번 랜덤 판교 사투리를 알려드릴게요")
                                    .pretendard(.medium, size: 16)
                                    .frame(height: 22)
                                    .foregroundStyle(Color("Gray#1"))
                            }
                            .padding(.horizontal, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Toggle(isOn: $isNotificationOn)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer()
                StepButton(title: "저장하기", isEnabled: isFormValid) {
                    Task {
                        await updateNotificationSchedule(isEnabled: isNotificationOn)

                        if selectedJob != storedJob {
                            storedAnimationName = HomeAnimationCatalog.randomName(
                                excluding: storedAnimationName
                            )
                            storedAnimationDate = Date.now.formatted(
                                .iso8601.year().month().day()
                            )
                        }

                        storedNickname = nickname
                        storedJob = selectedJob
                        dismiss()
                    }
                }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 34)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .ignoresSafeArea()
        }
        .onAppear {
            nickname = storedNickname
            selectedJob = storedJob
            isNotificationOn = storedNotification
        }
        .navigationBarBackButtonHidden(true)
    }

    @MainActor
    private func updateNotificationSchedule(isEnabled: Bool) async {
        if isEnabled {
            let didSchedule = await LocalNotificationCenter.shared.scheduleDailyLearningNotification()
            storedNotification = didSchedule
            isNotificationOn = didSchedule
        } else {
            LocalNotificationCenter.shared.cancelDailyLearningNotification()
            storedNotification = false
        }
    }
}


#Preview {
    SettingView()
}
