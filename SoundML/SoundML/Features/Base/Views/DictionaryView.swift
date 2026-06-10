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
    @Binding var shouldFocusSearch: Bool

    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SearchHistoryEntity.searchedAt, order: .reverse) private var searchHistories: [SearchHistoryEntity]

    @State private var serchTerm: String = ""
    @State private var selectedTermData: PangyoTerm? = nil
    @State private var isTermIndicatorVisible = false
    @State private var selectedInitial: String? = nil
    @State private var indicatorHideTask: Task<Void, Never>? = nil
    @State private var initialHideTask: Task<Void, Never>? = nil

    private var pangyoWords: [PangyoWordDTO] {
        PangyoDataManager.shared.sortedPangyoWords.isEmpty
            ? PangyoDataManager.sortForDictionary(DefaultPangyoWords.words)
            : PangyoDataManager.shared.sortedPangyoWords
    }

    private var pangyoDatabase: [PangyoTerm] {
        pangyoWords.map { word in
            PangyoTerm(
                id: word.id,
                term: word.word,
                engTerm: word.englishWord,
                definitions: word.meanings,
                example: word.examples
            )
        }
    }

    private var firstTermIDByInitial: [String: Int] {
        pangyoWords.reduce(into: [:]) { result, word in
            if result[word.initialConsonant] == nil {
                result[word.initialConsonant] = word.id
            }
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
                        SearchField(
                            text: $serchTerm,
                            shouldFocus: $shouldFocusSearch
                        )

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
                    .padding(.leading, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color("BG#2"))

                ScrollViewReader { proxy in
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
                                        .id(data.id)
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
                        .onScrollPhaseChange { _, newPhase in
                            if newPhase.isScrolling {
                                showTermIndicator()
                            } else {
                                scheduleTermIndicatorHide()
                            }
                        }

                        if serchTerm.isEmpty {
                            HStack {
                                Spacer()
                                TermIndicator { initial in
                                    showSelectedInitial(initial)

                                    guard let termID = firstTermIDByInitial[initial] else {
                                        return
                                    }

                                    showTermIndicator()

                                    withAnimation(.easeOut(duration: 0.12)) {
                                        proxy.scrollTo(termID, anchor: .top)
                                    }
                                }
                            }
                            .padding(.trailing, 8)
                            .padding(.top, 28)
                            .opacity(isTermIndicatorVisible ? 1 : 0)
                            .allowsHitTesting(isTermIndicatorVisible)
                            .animation(.easeInOut(duration: 0.25), value: isTermIndicatorVisible)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let selectedInitial {
                Text(selectedInitial)
                    .pretendard(.medium, size: 48)
                    .foregroundStyle(.black)
                    .padding(24)
                    .background(Color("BG#1"))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }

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
        .onDisappear {
            indicatorHideTask?.cancel()
            initialHideTask?.cancel()
        }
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

    private func showTermIndicator() {
        indicatorHideTask?.cancel()

        withAnimation(.easeInOut(duration: 0.25)) {
            isTermIndicatorVisible = true
        }
    }

    private func scheduleTermIndicatorHide() {
        indicatorHideTask?.cancel()

        indicatorHideTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))

            guard !Task.isCancelled else {
                return
            }

            withAnimation(.easeInOut(duration: 0.35)) {
                isTermIndicatorVisible = false
            }
        }
    }

    private func showSelectedInitial(_ initial: String) {
        initialHideTask?.cancel()

        withAnimation(.easeInOut(duration: 0.2)) {
            selectedInitial = initial
        }

        initialHideTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(700))

            guard !Task.isCancelled else {
                return
            }

            withAnimation(.easeInOut(duration: 0.2)) {
                selectedInitial = nil
            }
        }
    }
}

#Preview {
    NavigationStack {
        DictionaryView(shouldFocusSearch: .constant(false))
    }
    .modelContainer(for: SearchHistoryEntity.self, inMemory: true)
}
