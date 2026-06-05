//
//  MicView.swift
//  SoundML
//
//  Created by Chris on 6/1/26.
//

import SwiftUI

struct MicView: View {
    @ObservedObject var viewModel: SpeechViewModel

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text("판교 사투리")
                    .pretendard(.medium, size: 18)
                    .foregroundStyle(Color("Gray#1"))
                Text(pangyoTranscriptText)
                    .pretendard(.medium, size: 24)
                    .foregroundStyle(.black)
                    .lineLimit(3)
                    .frame(minHeight: 24 * 1.4 * 3, alignment: .topLeading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            .padding(.top, 82)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            
            VStack(alignment: .leading, spacing: 12) {
                Text("일상어")
                    .pretendard(.medium, size: 18)
                    .foregroundColor(Color("Gray#1"))
                normalizedTranscriptView
                    .pretendard(.medium, size: 24)
                    .lineLimit(3)
                    .frame(minHeight: 24 * 1.4 * 3, alignment: .topLeading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
            }
            .padding(.top, 24)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.bottom, 120)
        }
        .background(Color.clear)
        .ignoresSafeArea()
    }

    private var pangyoTranscriptText: String {
        guard !viewModel.rawTranscript.isEmpty else {
            return viewModel.isRecording ? "말하는 내용을 듣고 있어요" : "마이크 버튼을 한 번 더 누르면 녹음이 시작돼요"
        }

        return viewModel.rawTranscript
    }

    private var normalizedTranscriptText: String {
        guard !viewModel.transcript.isEmpty else {
            return viewModel.isRecording ? "변환할 문장을 기다리고 있어요" : "녹음 후 변환된 문장이 여기에 표시돼요"
        }

        return viewModel.transcript
    }

    private var normalizedTranscriptView: Text {
        Text(normalizedAttributedString)
    }

    private var normalizedAttributedString: AttributedString {
        guard !viewModel.transcriptSegments.isEmpty else {
            var attributedString = AttributedString(normalizedTranscriptText)
            attributedString.foregroundColor = .white
            return attributedString
        }

        return viewModel.transcriptSegments.reduce(into: AttributedString()) { attributedString, segment in
            var segmentString = AttributedString(segment.text)

            switch segment.annotationKind {
            case .preservedTerm:
                segmentString.foregroundColor = .blue
                segmentString.underlineStyle = .single
                segmentString.underlineColor = .blue
            case .switchedPangyoWord:
                segmentString.foregroundColor = .red
                segmentString.underlineStyle = .single
                segmentString.underlineColor = .red
            case nil:
                segmentString.foregroundColor = .white
            }

            attributedString.append(segmentString)
        }
    }
}
#Preview {
    MicView(viewModel: SpeechViewModel())
}
