//
//  TermIndicator.swift
//  SoundML
//
//  Created by 하진엽 on 6/7/26.
//

import SwiftUI
import UIKit

struct TermIndicator: View {
    private let initials = [
        "ㄱ", "ㄴ", "ㄷ", "ㄹ", "ㅁ", "ㅂ", "ㅅ",
        "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"
    ]
    private let rowHeight: CGFloat = 14
    private let rowSpacing: CGFloat = 12
    private let verticalPadding: CGFloat = 12

    var onSelect: (String) -> Void = { _ in }
    @State private var lastSelectedInitial: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(initials, id: \.self) { initial in
                Text(initial)
                    .pretendard(.medium, size: 10)
                    .frame(height: 14)
                    .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 12)
        .background(Color("Gray#3"))
        .cornerRadius(100)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    selectInitial(at: value.location.y)
                }
                .onEnded { _ in
                    lastSelectedInitial = nil
                }
        )
    }

    private func selectInitial(at locationY: CGFloat) {
        let rowStride = rowHeight + rowSpacing
        let adjustedY = locationY - verticalPadding
        let index = min(
            max(Int((adjustedY + rowSpacing / 2) / rowStride), 0),
            initials.count - 1
        )
        let initial = initials[index]

        guard initial != lastSelectedInitial else {
            return
        }

        lastSelectedInitial = initial
        UISelectionFeedbackGenerator().selectionChanged()
        onSelect(initial)
    }
}

#Preview {
    TermIndicator()
}
