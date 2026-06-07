//
//  DictionaryView.swift
//  SoundML
//
//  Created by 하진엽 on 6/5/26.
//

import SwiftUI
import SwiftData

struct PangyoTerm: Identifiable, Hashable {
    let id: Int
    let term: String
    let engTerm: String
    let definitions: [String]
    let example: String

    var definition: String {
        definitions.first ?? ""
    }
}

struct DictionaryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SearchHistoryEntity.searchedAt, order: .reverse) private var searchHistories: [SearchHistoryEntity]

    @State private var serchTerm: String = ""
    @State private var selectedTermData: PangyoTerm? = nil
    
    private var pangyoDatabase: [PangyoTerm] {
        let words = PangyoDataManager.shared.pangyoWords.isEmpty
            ? DefaultPangyoWords.words
            : PangyoDataManager.shared.pangyoWords

        return words.map { word in
            PangyoTerm(
                id: word.id,
                term: word.word,
                engTerm: word.englishWord,
                definitions: word.meanings,
                example: word.examples
            )
        }
    }
    
    var filteredResults: [PangyoTerm] {
        let query = serchTerm.trimmingCharacters(in: .whitespacesAndNewlines)

        return pangyoDatabase.filter { data in
            let matchKorean = data.term.contains(query)
            let matchEnglish = data.engTerm.localizedCaseInsensitiveContains(query)
            return matchKorean || matchEnglish
        }
    }
     
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 12) {
                    DictionaryBar()
                    VStack(alignment: .leading, spacing: 24) {
                        SearchField(text: $serchTerm)
                        
                        if !searchHistories.isEmpty && serchTerm.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(alignment: .center, spacing: 8) {
                                    ForEach(searchHistories, id: \.historyID) { history in
                                        SearchTermButton(
                                            title: history.displayTerm,
                                            onSelect: {
                                                openSearchHistory(history)
                                            },
                                            onDelete: {
                                                withAnimation(.easeInOut(duration: 0.25)) {
                                                    deleteSearchHistory(history)
                                                }
                                            }
                                        )
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color("BG#2"))
                
                ZStack(alignment: .top) {
                    ScrollView(.vertical, showsIndicators: false) {
                        if serchTerm.isEmpty {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                ForEach(pangyoDatabase) { (data: PangyoTerm) in
                                    NavigationLink(destination: DefinitionView(data: data)) {
                                        SearchResults(term: data.term, engTerm: data.engTerm, definition: data.definition)
                                    }
                                    .simultaneousGesture(
                                        TapGesture().onEnded {
                                            saveSearchHistory(for: data)
                                        }
                                    )
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 24)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                        }
                        
                        if !serchTerm.isEmpty {
                            LazyVStack(alignment: .leading, spacing: 0) {
                                if filteredResults.isEmpty {
                                    Text("'\(serchTerm)'에 대한 검색 결과가 없습니다.")
                                        .pretendard(.medium, size: 16)
                                        .foregroundStyle(Color("Gray#1"))
                                        .padding(.top, 40)
                                        .frame(maxWidth: .infinity, alignment: .center)
                                } else {
                                    ForEach(filteredResults) { (data: PangyoTerm) in
                                        NavigationLink(destination: destinationView(for: data)) {
                                            SearchResults(term: data.term, engTerm: data.engTerm, definition: data.definition)
                                        }
                                        .simultaneousGesture(
                                            TapGesture().onEnded {
                                                saveSearchHistory(for: data)
                                            }
                                        )
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                            .padding(.horizontal, 24)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                        }
                    }
                    .animation(.easeInOut(duration: 0.25), value: serchTerm)
                    
                    HStack {
                        Spacer()
                        TermIndicator()
                    }
                    .padding(.trailing, 8)
                    .padding(.top, 28)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            LinearGradient(
                gradient: Gradient(colors: [.white.opacity(0.0), .white.opacity(1.0)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 118)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }

        .navigationDestination(item: $selectedTermData) { (data: PangyoTerm) in
            DefinitionView(data: data)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .ignoresSafeArea()
    }
    
    @ViewBuilder
    private func destinationView(for data: PangyoTerm) -> some View {
        DefinitionView(data: data)
    }

    private func saveSearchHistory(for data: PangyoTerm) {
        let query = serchTerm.trimmingCharacters(in: .whitespacesAndNewlines)

        try? SearchHistoryStore.save(
            query: query.isEmpty ? data.term : query,
            matchedTermID: String(data.id),
            displayTerm: data.term,
            in: modelContext
        )
    }

    private func openSearchHistory(_ history: SearchHistoryEntity) {
        guard let term = pangyoDatabase.first(where: { String($0.id) == history.matchedTermID })
            ?? pangyoDatabase.first(where: { $0.term == history.displayTerm }) else {
            return
        }

        selectedTermData = term
    }

    private func deleteSearchHistory(_ history: SearchHistoryEntity) {
        try? SearchHistoryStore.delete(history, in: modelContext)
    }

    private func deleteAllSearchHistories() {
        try? SearchHistoryStore.deleteAll(histories: searchHistories, in: modelContext)
    }
}

#Preview {
    NavigationStack {
        DictionaryView()
    }
    .modelContainer(for: SearchHistoryEntity.self, inMemory: true)
}
