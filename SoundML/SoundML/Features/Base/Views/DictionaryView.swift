//
//  DictionaryView.swift
//  SoundML
//
//  Created by Day Chae on 6/1/26.
//

import SwiftUI

struct DictionaryView: View {
    @State private var searchText: String = ""
    @State private var selectedConsonant: String?
    @State private var recentTerms: [String] = ["씨레벨", "아삽", "얼라인", "듀데잇"]

    private let words: [DictionaryWord] = [
        DictionaryWord(
            term: "씨레벨",
            englishTerm: "C-Level",
            meanings: [
                "기업의 최고 경영진",
                "전략적인 의사결정을 내리고 기업의 방향성을 정하는 중요한 역할"
            ],
            example: "이번 이슈는 씨레벨에서 중점적으로 보고 있으니, 아삽으로 진행하기로 했어요.",
            initialConsonant: "ㅆ",
            aliases: ["c-level", "C-Level", "임원", "경영진"]
        ),
        DictionaryWord(
            term: "아삽",
            englishTerm: "As Soon As Possible",
            meanings: ["가능한 한 빨리 업무를 처리해야 하는 상황에서 사용"],
            example: "오늘 할 일은 아삽으로 처리해 주세요.",
            initialConsonant: "ㅇ",
            aliases: ["ASAP", "asap", "에이셉"]
        ),
        DictionaryWord(
            term: "얼라인",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㅇ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "듀데잇",
            englishTerm: "Due Date",
            meanings: ["특정 작업이나 프로젝트의 완료 기한"],
            example: "이 작업의 듀데잇은 이번 주 금요일입니다.",
            initialConsonant: "ㄷ",
            aliases: ["due date", "마감일", "기한"]
        ),
        DictionaryWord(
            term: "애자일",
            englishTerm: "Agile",
            meanings: ["상황에 따라 유연하고 빠르게 일하는 방식"],
            example: "이번 프로젝트는 애자일 방식으로 짧게 검증하면서 진행해요.",
            initialConsonant: "ㅇ",
            aliases: ["agile", "민첩한", "스크럼"]
        ),
        DictionaryWord(
            term: "린",
            englishTerm: "Lean",
            meanings: ["낭비를 최소화하고 효율성을 극대화해서 빠르게 일하는 방식"],
            example: "이번에는 린하게 핵심 기능부터 만들어서 확인해 봅시다.",
            initialConsonant: "ㄹ",
            aliases: ["lean", "효율", "낭비 제거"]
        ),
        DictionaryWord(
            term: "컨펌",
            englishTerm: "Confirm",
            meanings: ["확인하거나 승인하는 과정"],
            example: "최종 문구는 팀장님께 컨펌받고 배포할게요.",
            initialConsonant: "ㅋ",
            aliases: ["confirm", "확인", "승인"]
        ),
        DictionaryWord(
            term: "피드백",
            englishTerm: "Feedback",
            meanings: ["작업에 대한 의견이나 평가"],
            example: "초안 공유드렸으니 피드백 남겨 주세요.",
            initialConsonant: "ㅍ",
            aliases: ["feedback", "의견", "평가"]
        ),
        DictionaryWord(
            term: "기억",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㄱ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "니은",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㄴ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "멍청이",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㅁ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "비읍",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㅂ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "소고기",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㅅ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "지은이",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㅈ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "돼지고기",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㄷ",
            aliases: ["align", "정렬", "일치"]
        ),
        DictionaryWord(
            term: "하마",
            englishTerm: "Align",
            meanings: ["목표나 전략을 일치시키는 것"],
            example: "회의 전에 방향성을 얼라인하고 시작할게요.",
            initialConsonant: "ㅎ",
            aliases: ["align", "정렬", "일치"]
        ),
    ]

    private let consonants = ["ㄱ", "ㄴ", "ㄷ", "ㄹ", "ㅁ", "ㅂ", "ㅅ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"]
    private let alphabetIndexHeight: CGFloat = 304

    private var searchFilteredWords: [DictionaryWord] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !query.isEmpty else {
            return words
        }

        return words.filter { word in
            word.term.localizedCaseInsensitiveContains(query)
            || word.englishTerm.localizedCaseInsensitiveContains(query)
            || word.meanings.contains { $0.localizedCaseInsensitiveContains(query) }
            || word.aliases.contains { $0.localizedCaseInsensitiveContains(query) }
        }
    }

    private var groupedWords: [(consonant: String, words: [DictionaryWord])] {
        consonants.compactMap { consonant in
            let wordsInSection = searchFilteredWords
                .filter { $0.indexConsonant == consonant }
                .sorted { $0.term.localizedStandardCompare($1.term) == .orderedAscending }

            guard !wordsInSection.isEmpty else {
                return nil
            }

            return (consonant, wordsInSection)
        }
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.white.ignoresSafeArea()
        NavigationStack {
            ScrollViewReader { scrollProxy in
                ZStack(alignment: .bottomTrailing) {
                    Color.white.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                DictionaryBar()
                    VStack(alignment: .leading, spacing: 0) {
                        DictionaryBar()

                SearchField(text: $searchText)
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .onSubmit(addCurrentSearchTerm)
                        SearchField(text: $searchText)
                            .padding(.horizontal, 16)
                            .padding(.top, 24)
                            .onSubmit(addCurrentSearchTerm)
                            .onChange(of: searchText) { _, _ in
                                selectedConsonant = nil
                            }

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 28) {
                                recentSearchSection

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        recentSearchSection
                                VStack(alignment: .leading, spacing: 0) {
                                    Color.clear
                                        .frame(height: 0)
                                        .id("dictionaryResultsTop")

                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(filteredWords) { word in
                                SearchResults(term: word.term, engTerm: word.englishTerm, definition: word.definition)
                                    ForEach(groupedWords, id: \.consonant) { section in
                                        VStack(alignment: .leading, spacing: 0) {
                                            ForEach(section.words) { word in
                                                NavigationLink {
                                                    DictionaryDetailView(word: word)
                                                } label: {
                                                    SearchResults(
                                                        term: word.term,
                                                        engTerm: word.englishTerm,
                                                        definition: word.summaryDefinition
                                                    )
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                        .id(section.consonant)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                            .padding(.top, 28)
                            .padding(.bottom, 120)
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.top, 28)
                    .padding(.bottom, 120)
                    .ignoresSafeArea(edges: .top)

                    alphabetIndex(scrollProxy: scrollProxy)
                        .padding(.trailing, 8)
                        .padding(.bottom, 142)

                    TabBar()
                        .padding(.bottom, 34)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
                .navigationBarBackButtonHidden(true)
            }
            .ignoresSafeArea(edges: .top)

            alphabetIndex
                .padding(.trailing, 8)
                .padding(.bottom, 142)
        }
    }

    private var recentSearchSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                Text("최근 검색어")
                    .pretendard(.semibold, size: 20)
                    .foregroundStyle(.black)
                    .frame(height: 28)

                Spacer()

                Button("전체 삭제") {
                    recentTerms.removeAll()
                }
                .pretendard(.medium, size: 16)
                .foregroundStyle(Color("Gray#1"))
                .frame(height: 22)
            }
            .padding(.horizontal, 16)

            if !recentTerms.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(recentTerms, id: \.self) { term in
                            SearchTermButton(
                                title: term,
                                onSelect: {
                                    searchText = term
                                },
                                onDelete: {
                                    removeRecentTerm(term)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }

    private func alphabetIndex(scrollProxy: ScrollViewProxy) -> some View {
        GeometryReader { geometry in
            VStack(spacing: 9) {
                ForEach(consonants, id: \.self) { consonant in
                    Text(consonant)
                        .pretendard(.semibold, size: 11)
                        .foregroundStyle(selectedConsonant == consonant ? .black : .white)
                        .frame(width: 24, height: 11)
                        .background {
                            if selectedConsonant == consonant {
                                Circle()
                                    .fill(.white)
                                    .frame(width: 20, height: 20)
                            }
                        }
                }
            }
            .padding(.vertical, 16)
            .frame(width: geometry.size.width, height: geometry.size.height)
            .background {
                Capsule()
                    .fill(Color("BG#2"))
            }
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .local)
                    .onChanged { value in
                        guard let consonant = consonant(at: value.location.y, totalHeight: geometry.size.height) else {
                            return
                        }

                        scrollToConsonant(consonant, using: scrollProxy)
                    }
            )
        }
        .frame(width: 36, height: alphabetIndexHeight)
    }

    private func consonant(at yPosition: CGFloat, totalHeight: CGFloat) -> String? {
        guard totalHeight > 0 else {
            return nil
        }

        let clampedYPosition = min(max(yPosition, 0), totalHeight - 0.1)
        let rawIndex = Int((clampedYPosition / totalHeight) * CGFloat(consonants.count))
        let index = min(max(rawIndex, 0), consonants.count - 1)

        return consonants[index]
    }

    private func scrollToConsonant(_ consonant: String, using scrollProxy: ScrollViewProxy) {
        guard groupedWords.contains(where: { $0.consonant == consonant }) else {
            return
        }

        selectedConsonant = consonant

        withAnimation(.easeInOut(duration: 0.18)) {
            scrollProxy.scrollTo(consonant, anchor: .top)
        }
    }

    private func addCurrentSearchTerm() {
        let trimmedSearchText = searchText.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedSearchText.isEmpty else {
            return
        }

        recentTerms.removeAll { $0 == trimmedSearchText }
        recentTerms.insert(trimmedSearchText, at: 0)
    }

    private func removeRecentTerm(_ term: String) {
        recentTerms.removeAll { $0 == term }
    }
}

private struct DictionaryDetailView: View {
    @Environment(\.dismiss) private var dismiss

    let word: DictionaryWord

    var body: some View {
        ZStack(alignment: .top) {
            Color.white.ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Button {
                        dismiss()
                    } label: {
                        BackBar()
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .center, spacing: 12) {
                            Text(word.term)
                                .pretendard(.semibold, size: 34)
                                .foregroundStyle(.black)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)

                            TTSButton()
                        }
                        .padding(.top, 22)

                        Text(word.englishTerm)
                            .pretendard(.medium, size: 20)
                            .foregroundStyle(Color("Gray#1"))
                            .padding(.top, 18)

                        VStack(alignment: .leading, spacing: 16) {
                            ForEach(Array(word.meanings.enumerated()), id: \.offset) { offset, meaning in
                                Definition(index: offset + 1, definition: meaning)
                            }
                        }
                        .padding(.top, 30)

                        Example(example: word.example)
                            .padding(.top, 32)
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 48)
                }
            }
            .ignoresSafeArea(edges: .top)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct DictionaryWord: Identifiable {
    let id = UUID()
    let term: String
    let englishTerm: String
    let meanings: [String]
    let example: String
    let initialConsonant: String
    let aliases: [String]

    var summaryDefinition: String {
        meanings.joined(separator: " ")
    }

    var indexConsonant: String {
        switch initialConsonant {
        case "ㄲ":
            return "ㄱ"
        case "ㄸ":
            return "ㄷ"
        case "ㅃ":
            return "ㅂ"
        case "ㅆ":
            return "ㅅ"
        case "ㅉ":
            return "ㅈ"
        default:
            return initialConsonant
        }
    }
}

#Preview {
    DictionaryView()
}
