//
//  AudioLevelMeter.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

@preconcurrency import AVFoundation
import Foundation

enum AudioLevelMeter {
    static func normalizedAudioLevel(from buffer: AVAudioPCMBuffer) -> Float {
        guard let channelData = buffer.floatChannelData?.pointee,
              buffer.frameLength > 0 else {
            return 0
        }

        let frameCount = Int(buffer.frameLength)
        var sumOfSquares: Float = 0

        for index in 0..<frameCount {
            let sample = channelData[index]
            sumOfSquares += sample * sample
        }

        let rootMeanSquare = sqrt(sumOfSquares / Float(frameCount))
        let decibels = 20 * log10(max(rootMeanSquare, 0.000_001))

        return min(max((decibels + 50) / 50, 0), 1)
    }
}
