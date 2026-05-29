//
//  SearchHistoryEntity.swift
//  SoundML
//
//  Created by 케이 on 5/29/26.
//

//
//  SearchHistoryEntity.swift
//  SoundML
//

import Foundation
import SwiftData

@Model
final class SearchHistoryEntity {
    var historyID: UUID
    var query: String
    var normalizedQuery: String
    var searchedAt: Date
    var matchedTermID: String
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
