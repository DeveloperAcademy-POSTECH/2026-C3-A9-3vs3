//
//  HomeBar.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct HomeBar: View {
    let onSearchTap: () -> Void

    @AppStorage(AppStorageKey.homeSearchWord) private var displayedWord = "애자일"
    @AppStorage(AppStorageKey.homeSearchWordChangedAt) private var wordChangedAt = 0.0

    private var pangyoWords: [PangyoWordDTO] {
        let words = PangyoDataManager.shared.pangyoWords.isEmpty
            ? DefaultPangyoWords.words
            : PangyoDataManager.shared.pangyoWords

        return words
    }

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Image("AppLogo")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 48, height: 24)
                .foregroundStyle(.black)
            Button(action: onSearchTap) {
                HStack(alignment: .center, spacing: 8) {
                    Image("Search")
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Color("Gray#1"))
                    Text("'\(displayedWord)'")
                        .pretendard(.medium, size: 16)
                        .foregroundStyle(Color("Gray#1"))
                        .lineLimit(1)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay{
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color("Stroke"), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            NavigationLink(destination: SettingView().navigationBarBackButtonHidden(true)) {
                Image("Settings")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color("Gray#1"))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 70)
        .frame(height: 116)
        .frame(maxWidth: .infinity, alignment: .leading)
        .task {
            if wordChangedAt == 0 {
                wordChangedAt = Date.now.timeIntervalSince1970
            }

            while !Task.isCancelled {
                let elapsed = Date.now.timeIntervalSince1970 - wordChangedAt
                let remainingTime = max(20 - elapsed, 0)

                try? await Task.sleep(for: .seconds(remainingTime))

                guard !Task.isCancelled else { return }
                selectRandomWord()
                wordChangedAt = Date.now.timeIntervalSince1970
            }
        }
    }

    private func selectRandomWord() {
        let candidates = pangyoWords.map(\.word).filter { $0 != displayedWord }

        if let word = candidates.randomElement() {
            displayedWord = word
        }
    }
}

#Preview {
    HomeBar(onSearchTap: {})
}
