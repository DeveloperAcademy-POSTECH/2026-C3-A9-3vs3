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
            Text(viewModel.transcript)

            Button {
                viewModel.toggleRecognition()
            } label: {
                Text(viewModel.isRecording ? "중지" : "시작")
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }
}

#Preview {
    SpeechView()
}
