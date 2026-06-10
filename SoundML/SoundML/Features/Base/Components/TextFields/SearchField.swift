//
//  SearchField.swift
//  SoundML
//
//  Created by 하진엽 on 5/31/26.
//

import SwiftUI

struct SearchField: View {
    @Binding var text: String
    @Binding var shouldFocus: Bool

    @FocusState private var isFocused: Bool

    var body: some View {
        HStack(alignment:.center, spacing: 8){
            Image("Search")
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 20, height: 20)
                .foregroundStyle(Color("Gray#1"))
            TextField(
                "",
                text: $text,
                prompt: Text("검색어를 입력해주세요")
                    .font(.custom("Pretendard-Medium", size: 16))
                    .foregroundStyle(Color("Gray#1"))
            )
            .focused($isFocused)
            .submitLabel(.search)
            .foregroundStyle(.white)
            .pretendard(.medium, size: 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.all, 16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color("Gray#3"), lineWidth: 1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task(id: shouldFocus) {
            guard shouldFocus else { return }

            try? await Task.sleep(for: .milliseconds(200))

            guard !Task.isCancelled else { return }
            isFocused = true
            shouldFocus = false
        }
    }
}
