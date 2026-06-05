//
//  TextSpan.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

struct TextSpan: Equatable {
    let range: Range<String.Index>
    let text: String

    func overlaps(_ other: TextSpan) -> Bool {
        range.overlaps(other.range)
    }

    func overlaps(_ otherRange: Range<String.Index>) -> Bool {
        range.overlaps(otherRange)
    }
}
