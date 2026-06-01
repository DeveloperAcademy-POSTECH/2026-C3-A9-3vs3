//
//  UserDomain.swift
//  SoundML
//
//  Created by Codex on 6/1/26.
//

import Foundation

/// 온보딩/설정에서 선택하는 직업 및 신분 값입니다.
/// `AppStorageKey.selectedDomain`에는 이 enum의 `rawValue` 문자열을 저장합니다.
enum UserDomain: String, CaseIterable, Identifiable {
    case none = "없음"
    case planningBusiness = "기획 및 비즈니스"
    case design = "디자인"
    case development = "개발"
    case marketingGrowth = "마케팅 및 그로스"
    case managementSupport = "관리 및 서포트"
    case other = "기타"

    var id: String {
        rawValue
    }

    init?(storedValue: String) {
        guard !storedValue.isEmpty else {
            return nil
        }

        self.init(rawValue: storedValue)
    }
}
