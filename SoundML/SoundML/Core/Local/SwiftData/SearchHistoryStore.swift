//
//  SearchHistoryStore.swift
//  SoundML
//
//  Created by 케이 on 5/29/26.
//

import Foundation
import SwiftData

enum SearchHistoryStore {
    private static let maxHistoryCount = 5

    /// 최근 검색어를 저장합니다.
    /// - 같은 판교어를 다시 검색하면 새 기록을 만들지 않고 기존 기록의 시간을 최신으로 갱신합니다.
    /// - MVP에서는 검색 결과가 있는 단어만 저장 대상으로 전달받는 것을 전제로 합니다.
    /// - 저장 후 최근 검색어는 최신순 5개까지만 유지합니다.
    static func save(
        query: String,
        matchedTermID: String,
        displayTerm: String,
        in context: ModelContext
    ) throws {
        let normalizedQuery = query.normalizedForSearch

        let descriptor = FetchDescriptor<SearchHistoryEntity>(
            predicate: #Predicate { history in
                history.matchedTermID == matchedTermID
            }
        )

        if let existingHistory = try context.fetch(descriptor).first {
            existingHistory.query = query
            existingHistory.normalizedQuery = normalizedQuery
            existingHistory.displayTerm = displayTerm
            existingHistory.searchedAt = Date()
        } else {
            let newHistory = SearchHistoryEntity(
                query: query,
                normalizedQuery: normalizedQuery,
                matchedTermID: matchedTermID,
                displayTerm: displayTerm
            )

            context.insert(newHistory)
        }

        try trimHistoriesIfNeeded(in: context)
        try context.save()
    }

    /// 최근 검색어 하나를 삭제합니다.
    static func delete(
        _ history: SearchHistoryEntity,
        in context: ModelContext
    ) throws {
        context.delete(history)
        try context.save()
    }

    /// 최근 검색어 전체를 삭제합니다.
    static func deleteAll(
        histories: [SearchHistoryEntity],
        in context: ModelContext
    ) throws {
        histories.forEach { history in
            context.delete(history)
        }

        try context.save()
    }

    /// 최근 검색어가 최대 개수를 넘으면 가장 오래된 기록부터 삭제합니다.
    private static func trimHistoriesIfNeeded(in context: ModelContext) throws {
        let descriptor = FetchDescriptor<SearchHistoryEntity>(
            sortBy: [
                SortDescriptor(\.searchedAt, order: .reverse)
            ]
        )

        let histories = try context.fetch(descriptor)

        guard histories.count > maxHistoryCount else {
            return
        }

        histories.dropFirst(maxHistoryCount).forEach { history in
            context.delete(history)
        }
    }
}

private extension String {
    /// 검색어 비교를 쉽게 하기 위해 앞뒤 공백, 대소문자, 일부 구분자를 정리합니다.
    var normalizedForSearch: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "_", with: "")
    }
}
