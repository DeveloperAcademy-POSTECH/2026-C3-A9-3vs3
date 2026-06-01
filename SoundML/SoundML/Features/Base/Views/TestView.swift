//
//  TestView.swift
//  SoundML
//
//  Created by 하진엽 on 5/30/26.
//

import SwiftUI

struct TestView: View {
    @State private var inputSentence: String = "오늘 할 일은 아삽으로"
    @State private var inputTerm: String = "아삽"
    @State private var isNotificationOn = false
    @State private var nickname: String = ""
    @State private var serchTerm: String = ""
        
        var body: some View {
            VStack(spacing: 24) {
                NicknameField(text: $nickname)
                SearchField(text: $serchTerm)
                
                TTSButton()
                Toggle(isOn: $isNotificationOn)
                RandomSentence(sentence: inputSentence, term: inputTerm)
            }
        }
}

#Preview {
    TestView()
}
