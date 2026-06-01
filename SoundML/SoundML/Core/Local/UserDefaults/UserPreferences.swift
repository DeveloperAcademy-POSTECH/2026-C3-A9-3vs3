//
//  UserPreferences.swift
//  SoundML
//
//  Created by Codex on 6/1/26.
//

import Foundation

/// UserDefaults에 저장하는 사용자 설정값을 한 곳에서 관리합니다.
struct UserPreferences {
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    var nickname: String {
        get {
            userDefaults.string(forKey: AppStorageKey.nickname) ?? ""
        }
        set {
            userDefaults.set(newValue, forKey: AppStorageKey.nickname)
        }
    }

    /// nil은 아직 선택하지 않은 상태이고, `.none`은 사용자가 직접 "없음"을 선택한 상태입니다.
    var selectedDomain: UserDomain? {
        get {
            let storedValue = userDefaults.string(forKey: AppStorageKey.selectedDomain) ?? ""
            return UserDomain(storedValue: storedValue)
        }
        set {
            userDefaults.set(newValue?.rawValue ?? "", forKey: AppStorageKey.selectedDomain)
        }
    }

    var isNotificationEnabled: Bool {
        get {
            userDefaults.bool(forKey: AppStorageKey.isNotificationEnabled)
        }
        set {
            userDefaults.set(newValue, forKey: AppStorageKey.isNotificationEnabled)
        }
    }

    var hasCompletedOnboarding: Bool {
        get {
            userDefaults.bool(forKey: AppStorageKey.hasCompletedOnboarding)
        }
        set {
            userDefaults.set(newValue, forKey: AppStorageKey.hasCompletedOnboarding)
        }
    }

    /// 저장된 값이 없으면 앱 설치 후 첫 실행 상태로 보고 true를 반환합니다.
    var isFirstLaunch: Bool {
        get {
            guard userDefaults.object(forKey: AppStorageKey.isFirstLaunch) != nil else {
                return true
            }

            return userDefaults.bool(forKey: AppStorageKey.isFirstLaunch)
        }
        set {
            userDefaults.set(newValue, forKey: AppStorageKey.isFirstLaunch)
        }
    }

    var hasSeenMicrophonePermissionGuide: Bool {
        get {
            userDefaults.bool(forKey: AppStorageKey.hasSeenMicrophonePermissionGuide)
        }
        set {
            userDefaults.set(newValue, forKey: AppStorageKey.hasSeenMicrophonePermissionGuide)
        }
    }

    var hasRequestedMicrophonePermission: Bool {
        get {
            userDefaults.bool(forKey: AppStorageKey.hasRequestedMicrophonePermission)
        }
        set {
            userDefaults.set(newValue, forKey: AppStorageKey.hasRequestedMicrophonePermission)
        }
    }
}
