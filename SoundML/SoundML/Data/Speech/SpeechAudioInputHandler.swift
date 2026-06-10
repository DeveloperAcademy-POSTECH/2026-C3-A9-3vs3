//
//  SpeechAudioInputHandler.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

@preconcurrency import AVFoundation
import Foundation
import Speech

@MainActor
final class SpeechAudioInputHandler {
    private let audioEngine = AVAudioEngine()
    private var inputContinuation: AsyncStream<AnalyzerInput>.Continuation?

    var isRecording: Bool {
        audioEngine.isRunning
    }

    func activateSession() throws -> AVAudioFormat {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        return audioEngine.inputNode.outputFormat(forBus: 0)
    }

    func startInputStream(
        analysisFormat: AVAudioFormat,
        onAudioLevel: (@MainActor @Sendable (Float) -> Void)?,
        onBufferOverflow: (@MainActor @Sendable () -> Void)?
    ) throws -> AsyncStream<AnalyzerInput> {
        let inputNode = audioEngine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)
        let (inputSequence, inputBuilder) = AsyncStream.makeStream(
            of: AnalyzerInput.self,
            bufferingPolicy: .bufferingNewest(3)
        )
        let audioConverter = Self.makeAudioConverter(from: inputFormat, to: analysisFormat)

        inputContinuation = inputBuilder
        installAudioTap(
            inputNode: inputNode,
            inputFormat: inputFormat,
            analysisFormat: analysisFormat,
            audioConverter: audioConverter,
            inputBuilder: inputBuilder,
            onAudioLevel: onAudioLevel,
            onBufferOverflow: onBufferOverflow
        )

        audioEngine.prepare()

        do {
            try audioEngine.start()
        } catch {
            cleanup(reportCleanupError: false, onError: nil)
            throw error
        }

        return inputSequence
    }

    func cleanup(
        reportCleanupError: Bool,
        onError: ((Error) -> Void)?
    ) {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.reset()

        inputContinuation?.finish()
        inputContinuation = nil

        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            if reportCleanupError {
                onError?(error)
            }
        }
    }

    private func installAudioTap(
        inputNode: AVAudioInputNode,
        inputFormat: AVAudioFormat,
        analysisFormat: AVAudioFormat,
        audioConverter: AVAudioConverter?,
        inputBuilder: AsyncStream<AnalyzerInput>.Continuation,
        onAudioLevel: (@MainActor @Sendable (Float) -> Void)?,
        onBufferOverflow: (@MainActor @Sendable () -> Void)?
    ) {
        inputNode.removeTap(onBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { buffer, _ in
            let audioLevel = AudioLevelMeter.normalizedAudioLevel(from: buffer)

            Task { @MainActor in
                onAudioLevel?(audioLevel)
            }

            let analyzerBuffer: AVAudioPCMBuffer?

            if let audioConverter {
                analyzerBuffer = Self.convert(buffer, using: audioConverter, to: analysisFormat)
            } else {
                analyzerBuffer = buffer
            }

            guard let analyzerBuffer else {
                return
            }

            let yieldResult = inputBuilder.yield(AnalyzerInput(buffer: analyzerBuffer))
            if case .dropped(_) = yieldResult {
                Task { @MainActor in
                    onBufferOverflow?()
                }
            }
        }
    }

    private static func makeAudioConverter(
        from inputFormat: AVAudioFormat,
        to outputFormat: AVAudioFormat
    ) -> AVAudioConverter? {
        guard inputFormat.sampleRate != outputFormat.sampleRate ||
                inputFormat.channelCount != outputFormat.channelCount ||
                inputFormat.commonFormat != outputFormat.commonFormat else {
            return nil
        }

        return AVAudioConverter(from: inputFormat, to: outputFormat)
    }

    private static func convert(
        _ buffer: AVAudioPCMBuffer,
        using audioConverter: AVAudioConverter,
        to outputFormat: AVAudioFormat
    ) -> AVAudioPCMBuffer? {
        let outputFrameCapacity = AVAudioFrameCount(
            Double(buffer.frameLength) * outputFormat.sampleRate / buffer.format.sampleRate
        ) + 1

        guard let outputBuffer = AVAudioPCMBuffer(
            pcmFormat: outputFormat,
            frameCapacity: outputFrameCapacity
        ) else {
            return nil
        }

        var conversionError: NSError?
        var didProvideInput = false
        let status = audioConverter.convert(to: outputBuffer, error: &conversionError) { _, outStatus in
            guard !didProvideInput else {
                outStatus.pointee = .noDataNow
                return nil
            }

            didProvideInput = true
            outStatus.pointee = .haveData
            return buffer
        }

        guard conversionError == nil else {
            return nil
        }

        switch status {
        case .haveData, .inputRanDry:
            return outputBuffer
        case .endOfStream, .error:
            return nil
        @unknown default:
            return nil
        }
    }
}
