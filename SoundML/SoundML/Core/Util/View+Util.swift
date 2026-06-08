//
//  View+Util.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

import SwiftUI

extension View {
    func pretendard(_ weight: PretendardWeight, size: CGFloat) -> some View {
        modifier(PretendardTextStyle(weight: weight, size: size))
    }
}
