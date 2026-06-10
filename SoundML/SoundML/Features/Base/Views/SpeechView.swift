//
//  SpeechView.swift
//  SoundML
//
//  Created by 하진엽 on 6/4/26.
//

import SwiftUI

struct SpeechView: View {

    let namespace: Namespace.ID
    @ObservedObject var viewModel: SpeechViewModel
    @State private var selectedTermData: PangyoTerm?
    @State private var pangyoScrollPosition = ScrollPosition()
    @State private var normalizedScrollPosition = ScrollPosition()
    @State private var activeTranscriptScrollArea: TranscriptScrollArea?
    @State private var isSynchronizingTranscriptScroll = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            VStack(alignment: .leading, spacing: 12) {
                Text("판교 사투리")
                    .pretendard(.medium, size: 18)
                    .frame(height: 25)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(Color("Gray#1"))
                ScrollView(.vertical, showsIndicators: false) {
                    Text(TranslatorTextFactory.make(
                        segments: viewModel.rawTranscriptSegments,
                        fallbackText: pangyoTranscriptText,
                        fallbackColor: viewModel.rawTranscript.isEmpty ? Color("Gray#1") : .black,
                        defaultColor: .black,
                        annotationColor: .black,
                        linkFor: transcriptLink(for:)
                    ))
                        .lineSpacing(9.6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Color.clear
                        .frame(height: 1)
                }
                .frame(height: 170, alignment: .topLeading)
                .scrollPosition($pangyoScrollPosition)
                .onScrollPhaseChange { _, newPhase in
                    updateActiveTranscriptScrollArea(.pangyo, isScrolling: newPhase.isScrolling)
                }
                .onScrollGeometryChange(for: CGFloat.self) { geometry in
                    geometry.contentOffset.y
                } action: { _, newOffset in
                    synchronizeTranscriptScroll(from: .pangyo, yOffset: newOffset)
                }
                .onChange(of: viewModel.rawTranscript) { _, _ in
                    withAnimation(.easeInOut(duration: 0.2)) {
                        pangyoScrollPosition.scrollTo(edge: .bottom)
                    }
                }
            }
            .padding(.all, 24)
            .padding(.top, 62)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color("BG#1"))

            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("일상어")
                        .pretendard(.medium, size: 18)
                        .frame(height: 25)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(Color("Gray#1"))
                    ScrollView(.vertical, showsIndicators: false) {
                        Text(TranslatorTextFactory.make(
                            segments: viewModel.transcriptSegments,
                            fallbackText: normalizedTranscriptText,
                            fallbackColor: viewModel.transcript.isEmpty ? Color("Gray#1") : .white,
                            defaultColor: .white,
                            annotationColor: .white,
                            linkFor: transcriptLink(for:)
                        ))
                            .lineSpacing(9.6)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Color.clear
                            .frame(height: 1)
                    }
                    .frame(height: 170, alignment: .topLeading)
                    .scrollPosition($normalizedScrollPosition)
                    .onScrollPhaseChange { _, newPhase in
                        updateActiveTranscriptScrollArea(.normalized, isScrolling: newPhase.isScrolling)
                    }
                    .onScrollGeometryChange(for: CGFloat.self) { geometry in
                        geometry.contentOffset.y
                    } action: { _, newOffset in
                        synchronizeTranscriptScroll(from: .normalized, yOffset: newOffset)
                    }
                    .onChange(of: viewModel.transcript) { _, _ in
                        withAnimation(.easeInOut(duration: 0.2)) {
                            normalizedScrollPosition.scrollTo(edge: .bottom)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.all, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background {
                Color("BG#2")
                    .matchedGeometryEffect(id: "tabBarBackground", in: namespace)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .environment(\.openURL, OpenURLAction { url in
            handleTranscriptLink(url)
        })
        .navigationDestination(item: $selectedTermData) { data in
            DefinitionView(data: data)
        }
    }

    private var pangyoTranscriptText: String {
        guard !viewModel.rawTranscript.isEmpty else {
            return viewModel.isRecording ? "..." : "판교 사투리를 들려주세요"
            
        }

        return viewModel.rawTranscript
    }

    private var normalizedTranscriptText: String {
        guard !viewModel.transcript.isEmpty else {
            return viewModel.isRecording ? "..." : ""
        }

        return viewModel.transcript
    }

    private func updateActiveTranscriptScrollArea(
        _ area: TranscriptScrollArea,
        isScrolling: Bool
    ) {
        if isScrolling {
            activeTranscriptScrollArea = area
        } else if activeTranscriptScrollArea == area {
            activeTranscriptScrollArea = nil
        }
    }

    private func synchronizeTranscriptScroll(
        from area: TranscriptScrollArea,
        yOffset: CGFloat
    ) {
        guard activeTranscriptScrollArea == area,
              !isSynchronizingTranscriptScroll else {
            return
        }

        isSynchronizingTranscriptScroll = true
        let targetOffset = max(0, yOffset)
        var transaction = Transaction()
        transaction.disablesAnimations = true

        withTransaction(transaction) {
            switch area {
            case .pangyo:
                normalizedScrollPosition.scrollTo(y: targetOffset)
            case .normalized:
                pangyoScrollPosition.scrollTo(y: targetOffset)
            }
        }

        Task { @MainActor in
            isSynchronizingTranscriptScroll = false
        }
    }

    private func transcriptLink(for word: PangyoWordDTO) -> URL? {
        URL(string: "soundml://pangyo-term/\(word.id)")
    }

    private func handleTranscriptLink(_ url: URL) -> OpenURLAction.Result {
        guard url.scheme == "soundml",
              url.host == "pangyo-term",
              let idString = url.pathComponents.dropFirst().first,
              let id = Int(idString),
              let word = pangyoWord(id: id) else {
            return .systemAction
        }

        selectedTermData = pangyoTerm(from: word)
        return .handled
    }

    private func pangyoWord(id: Int) -> PangyoWordDTO? {
        let words = PangyoDataManager.shared.pangyoWords.isEmpty
            ? DefaultPangyoWords.words
            : PangyoDataManager.shared.pangyoWords

        return words.first { $0.id == id }
    }

    private func pangyoTerm(from word: PangyoWordDTO) -> PangyoTerm {
        PangyoTerm(
            id: word.id,
            term: word.word,
            engTerm: word.englishWord,
            definitions: word.meanings,
            example: word.examples
        )
    }
}

private enum TranscriptScrollArea: Equatable {
    case pangyo
    case normalized
}
