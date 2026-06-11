//
//  Translator.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI
import UIKit

struct Translator: View {
    @State private var inputText = ""
    @State private var normalizationResult: TranscriptNormalizationResult?
    @State private var selectedTermData: PangyoTerm?
    @State private var isInputFocused = false

    private var pangyoWords: [PangyoWordDTO] {
        PangyoDataManager.shared.pangyoWords.isEmpty
            ? DefaultPangyoWords.words
            : PangyoDataManager.shared.pangyoWords
    }

    private var isInputEmpty: Bool {
        inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        VStack(alignment: .leading){
            VStack(alignment: .leading, spacing: 12){
                HStack(alignment: .center){
                    Text("판교 사투리")
                        .pretendard(.medium, size: 14)
                        .foregroundStyle(Color("Gray#1"))
                        .frame(height: 20)
                    Spacer()
                    Button {
                        inputText = ""
                        updateTranslation(for: "")
                    } label: {
                        Image("X")
                            .renderingMode(.template)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 20, height: 20)
                            .foregroundStyle(Color("Gray#1"))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                TranslatorInput(
                    text: $inputText,
                    isFocused: $isInputFocused,
                    placeholder: "판교 사투리를 입력해 주세요.",
                    textColor: .black,
                    placeholderColor: UIColor(Color("Gray#1")),
                    onReturn: dismissKeyboard
                )
                .frame(height: 84)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
                .contentShape(Rectangle())
                .onTapGesture {
                    dismissKeyboard()
                }
            VStack(alignment: .leading, spacing: 12){
                Text("일상어")
                    .pretendard(.medium, size: 14)
                    .foregroundStyle(Color("Gray#1"))
                    .frame(height: 20)
                ScrollViewReader { proxy in
                    ScrollView(.vertical, showsIndicators: false) {
                        Text(translatedAttributedString)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Color.clear
                            .frame(height: 1)
                            .id("translatorResultBottom")
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .onChange(of: translatedText) { _, _ in
                        withAnimation(.easeInOut(duration: 0.2)) {
                            proxy.scrollTo("translatorResultBottom", anchor: .bottom)
                        }
                    }
                }
            }
            .padding(.all, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 194)
            .background{
                RoundedRectangle(cornerRadius: 16)
                    .foregroundStyle(Color("BG#2"))
            }
            .contentShape(Rectangle())
            .onTapGesture {
                dismissKeyboard()
            }
        }
        .padding(.top, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background{
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(Color("BG#1"))
        }
        .onAppear {
            updateTranslation(for: inputText)
        }
        .onChange(of: inputText) { _, newValue in
            handleInputChange(newValue)
        }
        .environment(\.openURL, OpenURLAction { url in
            handleTranscriptLink(url)
        })
        .navigationDestination(item: $selectedTermData) { data in
            DefinitionView(data: data)
        }
    }

    private var translatedText: String {
        normalizationResult?.text ?? ""
    }

    private var translatedAttributedString: AttributedString {
        guard !isInputEmpty else {
            return TranslatorTextFactory.placeholder
        }

        guard let normalizationResult else {
            return TranslatorTextFactory.plainText(inputText)
        }

        return TranslatorTextFactory.make(
            text: normalizationResult.text,
            annotations: normalizationResult.annotations,
            annotationColor: .white,
            linkFor: transcriptLink(for:)
        )
    }

    private func handleInputChange(_ text: String) {
        guard text.contains("\n") else {
            updateTranslation(for: text)
            return
        }

        inputText = text
            .split(whereSeparator: \.isNewline)
            .joined(separator: " ")
        dismissKeyboard()
        updateTranslation(for: inputText)
    }

    private func updateTranslation(for text: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            normalizationResult = nil
            return
        }

        let normalizer = TranscriptNormalizer(
            dictionaryMatcher: DictionaryMatcher(words: pangyoWords),
            isDebugPrintEnabled: false
        )
        normalizationResult = normalizer.normalizeWithAnnotations(text)
    }

    private func transcriptLink(for word: PangyoWordDTO) -> URL? {
        URL(string: "soundml://pangyo-term/\(word.id)")
    }

    private func handleTranscriptLink(_ url: URL) -> OpenURLAction.Result {
        guard url.scheme == "soundml",
              url.host == "pangyo-term",
              let idString = url.pathComponents.dropFirst().first,
              let id = Int(idString),
              let word = pangyoWords.first(where: { $0.id == id }) else {
            return .systemAction
        }

        selectedTermData = PangyoTerm(
            id: word.id,
            term: word.word,
            engTerm: word.englishWord,
            definitions: word.meanings,
            example: word.examples
        )
        return .handled
    }

    private func dismissKeyboard() {
        isInputFocused = false
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

#Preview {
    Translator()
}
