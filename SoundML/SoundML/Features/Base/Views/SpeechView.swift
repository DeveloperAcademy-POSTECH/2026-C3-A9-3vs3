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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            VStack(alignment: .leading, spacing: 12) {
                Text("판교 사투리")
                    .pretendard(.medium, size: 18)
                    .frame(height: 25)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(Color("Gray#1"))
                Text(pangyoTranscriptText)
                    .pretendard(.medium, size: 24)
                    .frame(height: 102, alignment: .topLeading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(viewModel.rawTranscript.isEmpty ? Color("Gray#1") : .black)
                    .lineLimit(3)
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
                    Text(normalizedAttributedString)
                        .pretendard(.medium, size: 24)
                        .frame(height: 102, alignment: .topLeading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(3)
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

    private var normalizedAttributedString: AttributedString {
        guard !viewModel.transcriptSegments.isEmpty else {
            var attributedString = AttributedString(normalizedTranscriptText)
            attributedString.foregroundColor = viewModel.transcript.isEmpty ? Color("Gray#1") : .white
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
