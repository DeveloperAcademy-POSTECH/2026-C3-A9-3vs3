//
//  KoreanParticle.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation
///조사 분리 수정 필요!!
struct KoreanParticle: Equatable {
    let text: String
    let range: Range<String.Index>

    static let knownParticles: [String] = [
        "으로부터", "로부터", "에게서", "한테서", "께서는",
        "으로서", "으로써", "에게", "한테", "께서", "처럼", "보다", "까지", "부터", "마다", "조차", "마저",
        "이라도", "라도", "이나", "나", "이랑", "랑", "하고",
        "하게", "하", "라",
        "으로", "로", "에서", "에게", "께", "와", "과", "은", "는", "이", "가", "을", "를", "의", "에", "도", "만"
    ].sorted { $0.count > $1.count }
}
