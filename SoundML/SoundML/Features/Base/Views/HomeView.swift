//
//  HomeView.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct HomeView: View {
    let onSearchTap: () -> Void

    @AppStorage(AppStorageKey.nickname) private var storedNickname: String = "바우와우"
    @AppStorage(AppStorageKey.homeAnimationName) private var storedAnimationName: String = ""
    @AppStorage(AppStorageKey.homeAnimationDate) private var storedAnimationDate: String = ""
    @StateObject private var speechController = HomeCharacterSpeechController()
    @State private var isCharacterAnimationPlaying = false
    @State private var speechTask: Task<Void, Never>?
    @State private var speechRequestID = 0

    private var todayAnimationName: String {
        HomeAnimationCatalog.names.contains(storedAnimationName)
            ? storedAnimationName
            : HomeAnimationCatalog.names[0]
    }

    private var todayPangyoWord: PangyoWordDTO {
        let words = PangyoDataManager.shared.pangyoWords.isEmpty
            ? DefaultPangyoWords.words
            : PangyoDataManager.shared.pangyoWords

        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return words[day % words.count]
    }

    var body: some View {
        let todayWord = todayPangyoWord
        let todayTerm = PangyoTerm(
            id: todayWord.id,
            term: todayWord.word,
            engTerm: todayWord.englishWord,
            definitions: todayWord.meanings,
            example: todayWord.examples
        )

        ZStack(alignment: .top) {
            Color.white
                .ignoresSafeArea()
            VStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    HomeBar(onSearchTap: onSearchTap)
                    HStack(alignment: .center, spacing: 0){
                        VStack(alignment: .leading, spacing: 0) {
                            Nickname(nickname: storedNickname)
                            RandomSentence(sentence: todayWord.dailySentence, term: todayWord.word)
                        }
                        .padding(.leading, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        RasterLottieView(
                            resourceName: todayAnimationName,
                            isPlaying: isCharacterAnimationPlaying,
                            onTap: {
                                speakTodayMessage(sentence: todayWord.dailySentence)
                            }
                        )
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .leading, spacing: 24) {
                        NavigationLink(destination: DefinitionView(data: todayTerm)) {
                            RandomTerm(
                                term: todayWord.word,
                                engTerm: todayWord.englishWord,
                                definition: todayWord.meanings.first ?? ""
                            )
                        }
                        .buttonStyle(.plain)
                        VStack(alignment: .leading, spacing: 12){
                            Text("판교 사투리 번역기")
                                .pretendard(.semibold, size: 20)
                                .frame(height: 28)
                                .foregroundStyle(.black)
                                .padding(.horizontal, 8)
                            Translator()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Spacer()
                    .frame(height: 106)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .ignoresSafeArea()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .ignoresSafeArea()
        .onAppear {
            refreshDailyAnimationIfNeeded()
            speechController.prepare(for: todayAnimationName)
        }
        .onChange(of: todayAnimationName) { _, newValue in
            speechController.prepare(for: newValue)
        }
        .onDisappear {
            speechTask?.cancel()
            speechTask = nil
            speechController.stop()
            isCharacterAnimationPlaying = false
        }
    }

    private func refreshDailyAnimationIfNeeded() {
        let todayKey = Date.now.formatted(.iso8601.year().month().day())

        guard storedAnimationDate != todayKey
                || !HomeAnimationCatalog.names.contains(storedAnimationName) else {
            return
        }

        storedAnimationName = HomeAnimationCatalog.randomName(excluding: storedAnimationName)
        storedAnimationDate = todayKey
    }

    private func speakTodayMessage(sentence: String) {
        let message = "\(storedNickname). \(sentence)"
        let characterName = todayAnimationName
        speechRequestID += 1
        let requestID = speechRequestID

        speechTask?.cancel()
        isCharacterAnimationPlaying = true

        speechTask = Task {
            await speechController.speakSentence(message, for: characterName)

            guard !Task.isCancelled,
                  requestID == speechRequestID else {
                return
            }

            isCharacterAnimationPlaying = false
        }
    }
}

#Preview {
    HomeView(onSearchTap: {})
}
