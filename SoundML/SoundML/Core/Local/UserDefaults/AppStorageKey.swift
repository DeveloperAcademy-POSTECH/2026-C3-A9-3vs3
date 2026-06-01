//
//  AppStorageKey.swift
//  SoundML
//
//  Created by 백현진 on 5/26/26.
//

import Foundation

/// 앱 전역에서 사용하는 `AppStorage` 키 값을 정의한 열거형입니다.
/// 문자열 하드코딩을 방지하고, 키 관리의 일관성을 유지하기 위해 사용됩니다.
enum AppStorageKey {
    /// 앱 설치 후 첫 실행 여부를 판단하기 위한 값입니다.
    /// 초기 세팅이나 최초 진입 처리에 사용할 수 있습니다.
    static let isFirstLaunch = "isFirstLaunch"

    /// 사용자가 온보딩을 완료했는지 판단하기 위한 값입니다.
    /// 온보딩 화면을 다시 보여줄지 여부에 사용합니다.
    static let hasCompletedOnboarding = "hasCompletedOnboarding"

    static let nickname = "nickname"
    static let selectedDomain = "selectedDomain"
    static let isNotificationEnabled = "isNotificationEnabled"
    static let hasSeenMicrophonePermissionGuide = "hasSeenMicrophonePermissionGuide"
    static let hasRequestedMicrophonePermission = "hasRequestedMicrophonePermission"
}
