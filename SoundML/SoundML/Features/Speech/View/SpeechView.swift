//
//  SpeechView.swift
//  SoundML
//
//  Created by 백현진 on 5/29/26.
//

import SwiftUI

struct SpeechView: View {
    @StateObject var viewModel = SpeechViewModel()
    
    var body: some View {
        VStack {
            highlightedTranscriptText

            Button {
                viewModel.toggleRecognition()
            } label: {
                Text(viewModel.isRecording ? "중지" : "시작")
            }

            Button {
                viewModel.runConsoleNormalizationTest()
            } label: {
                Text("콘솔 테스트")
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }

    private var highlightedTranscriptText: Text {
        guard !viewModel.transcriptSegments.isEmpty else {
            return Text(viewModel.transcript)
        }

        return viewModel.transcriptSegments.reduce(Text("")) { partialText, segment in
            partialText + text(for: segment)
        }
    }

    private func text(for segment: TranscriptDisplaySegment) -> Text {
        let text = Text(segment.text)

        switch segment.annotationKind {
        case .preservedTerm:
            return text.underline(true, color: .blue)
        case .switchedPangyoWord:
            return text.underline(true, color: .red)
        case nil:
            return text
        }
    }
}

#Preview {
    SpeechView()
}
