//
//  SearchHistoryEntity.swift
//  SoundML
//
//  Created by 케이 on 5/29/26.
//

import Foundation
import SwiftData

/// 최근 검색어 한 개를 로컬 기기에 저장하기 위한 SwiftData 모델입니다.
@Model
final class SearchHistoryEntity {
    /// 검색 기록 자체를 구분하기 위한 고유 ID입니다.
    var historyID: UUID

    /// 사용자가 실제로 입력한 검색어입니다. 예: "ASAP", "에이셉"
    var query: String

    /// 검색어나 중복 여부를 비교하기 쉽게 정리한 값입니다. 예: "ASAP" -> "asap"
    var normalizedQuery: String

    /// 검색한 시간입니다. 최근 검색어를 최신순으로 정렬할 때 사용합니다.
    var searchedAt: Date

    /// JSON 판교어 데이터와 연결하기 위한 ID입니다. 예: JSON의 "asap" ID
    var matchedTermID: String

    /// 최근 검색어 화면에 보여줄 대표 판교어입니다. 예: 사용자가 "ASAP"을 검색해도 "아삽" 표시
    var displayTerm: String

    init(
        historyID: UUID = UUID(),
        query: String,
        normalizedQuery: String,
        searchedAt: Date = Date(),
        matchedTermID: String,
        displayTerm: String
    ) {
        self.historyID = historyID
        self.query = query
        self.normalizedQuery = normalizedQuery
        self.searchedAt = searchedAt
        self.matchedTermID = matchedTermID
        self.displayTerm = displayTerm
    }
}
