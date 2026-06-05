//
//  PreservedTermDetecting.swift
//  SoundML
//
//  Created by 백현진 on 6/1/26.
//

import Foundation

protocol PreservedTermDetecting {
    func detect(in text: String) -> [TextSpan]
}
