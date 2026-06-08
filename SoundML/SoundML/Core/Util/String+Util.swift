//
//  String+Util.swift
//  SoundML
//
//  Created by 백현진 on 5/26/26.
//

import Foundation

extension String {
    /// 검색어 비교를 쉽게 하기 위해 앞뒤 공백, 대소문자, 일부 구분자를 정리합니다.
    var normalizedForSearch: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "_", with: "")
    }
}
