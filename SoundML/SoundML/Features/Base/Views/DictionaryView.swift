//
//  DictionaryView.swift
//  SoundML
//
//  Created by 하진엽 on 6/5/26.
//

import SwiftUI
import SwiftData

struct PangyoTerm: Identifiable, Hashable {
    let id = UUID()
    let term: String
    let engTerm: String
    let definition: String
}

struct DictionaryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SearchHistoryEntity.searchedAt, order: .reverse) private var searchHistories: [SearchHistoryEntity]

    @State private var serchTerm: String = ""
    @State private var selectedTermData: PangyoTerm? = nil
    
    let pangyoDatabase: [PangyoTerm] = [
        PangyoTerm(term: "씨레벨", engTerm: "C-Level", definition: "기업의 최고 경영진. 전략적인 의사결정을 내리고 기업의 방향성을 정하는 중요한 역할"),
        PangyoTerm(term: "아삽", engTerm: "As Soon As Possible", definition: "가능한 한 빨리 업무를 처리해야 하는 상황에서 사용"),
        PangyoTerm(term: "얼라인", engTerm: "Align", definition: "목표나 전략을 일치시키는 것"),
        PangyoTerm(term: "듀데잇", engTerm: "Due Date", definition: "특정 작업이나 프로젝트의 완료 기한"),
        PangyoTerm(term: "애자일", engTerm: "Agile", definition: "상황에 따라 유연하고 빠르게 일하는 방식"),
        PangyoTerm(term: "린", engTerm: "Lean", definition: "낭비를 최소화하고 효율성을 극대화해서 빠르게 일하는 방식"),
        PangyoTerm(term: "컨펌", engTerm: "Confirm", definition: "확인하거나 승인하는 과정")
    ]
    
    var filteredResults: [PangyoTerm] {
        pangyoDatabase.filter { data in
            let matchKorean = data.term.contains(serchTerm)
            let matchEnglish = data.engTerm.localizedCaseInsensitiveContains(serchTerm)
            return matchKorean || matchEnglish
        }
    }
     
    var body: some View {
        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()
            
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    DictionaryBar()
                    
                    VStack(alignment: .leading, spacing: 24) {
                        SearchField(text: $serchTerm)
                        
                        if !searchHistories.isEmpty && serchTerm.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(alignment: .center) {
                                    Text("최근 검색어")
                                        .pretendard(.semibold, size: 18)
                                        .frame(height: 25)
                                        .foregroundStyle(.black)
                                    Spacer()
                                    Button(action: {
                                        withAnimation(.easeInOut(duration: 0.25)) {
                                            deleteAllSearchHistories()
                                        }
                                    }) {
                                        Text("전체 삭제")
                                            .pretendard(.medium, size: 16)
                                            .frame(height: 22)
                                            .foregroundStyle(Color("Gray#1"))
                                    }
                                    .buttonStyle(.plain)
                                }
                                .padding(.horizontal, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(searchHistories, id: \.historyID) { history in
                                            SearchTermButton(
                                                title: history.displayTerm,
                                                onDelete: {
                                                    withAnimation(.easeInOut(duration: 0.25)) {
                                                        deleteSearchHistory(history)
                                                    }
                                                }
                                            )
                                        }
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .transition(.opacity)
                        }
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)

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
            }
            .animation(.easeInOut(duration: 0.25), value: serchTerm)
            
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
            matchedTermID: data.term,
            displayTerm: data.term,
            in: modelContext
        )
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
