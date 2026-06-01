//
//  FontExtension.swift
//  SoundML
//
//  Created by 하진엽 on 5/29/26.
//

import SwiftUI

enum PretendardWeight: String {
    case medium = "Pretendard-Medium"
    case semibold = "Pretendard-SemiBold"
}

extension Font {
    static func pretendard(_ weight: PretendardWeight, size: CGFloat) -> Font {
        .custom(weight.rawValue, size: size)
    }
}

struct PretendardTextStyle: ViewModifier {
    let weight: PretendardWeight
    let size: CGFloat

    private var lineHeight: CGFloat {
        size * 1.4
    }

    private var letterSpacing: CGFloat {
        size * -0.025
    }

    private var lineSpacing: CGFloat {
        lineHeight - size
    }

    func body(content: Content) -> some View {
        content
            .font(.pretendard(weight, size: size))
            .tracking(letterSpacing)
            .lineSpacing(lineSpacing)
    }
}

extension View {
    func pretendard(_ weight: PretendardWeight, size: CGFloat) -> some View {
        modifier(PretendardTextStyle(weight: weight, size: size))
    }
}
