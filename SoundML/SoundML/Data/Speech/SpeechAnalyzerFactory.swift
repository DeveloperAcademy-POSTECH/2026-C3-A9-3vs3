//
//  SpeechAnalyzerFactory.swift
//  SoundML
//
//  Created by 백현진 on 6/8/26.
//

@preconcurrency import AVFoundation
import Foundation
import Speech

struct SpeechAnalyzerConfiguration {
    let modules: [any SpeechModule]
    let speechTranscriber: SpeechTranscriber?
    let dictationTranscriber: DictationTranscriber?
}

struct SpeechAnalyzerFactory {
    func makeConfiguration(locale: Locale) async throws -> SpeechAnalyzerConfiguration {
        if SpeechTranscriber.isAvailable,
           let supportedLocale = await SpeechTranscriber.supportedLocale(equivalentTo: locale) {
            let transcriber = SpeechTranscriber(
                locale: supportedLocale,
                transcriptionOptions: [.etiquetteReplacements],
                reportingOptions: [.volatileResults, .fastResults],
                attributeOptions: [.transcriptionConfidence]
            )

            return SpeechAnalyzerConfiguration(
                modules: [transcriber],
                speechTranscriber: transcriber,
                dictationTranscriber: nil
            )
        }

        guard let supportedLocale = await DictationTranscriber.supportedLocale(equivalentTo: locale) else {
            throw SpeechRecognitionError.speechRecognizerUnavailable
        }

        let transcriber = DictationTranscriber(
            locale: supportedLocale,
            contentHints: [.shortForm],
            transcriptionOptions: [.punctuation],
            reportingOptions: [.volatileResults, .frequentFinalization],
            attributeOptions: []
        )

        return SpeechAnalyzerConfiguration(
            modules: [transcriber],
            speechTranscriber: nil,
            dictationTranscriber: transcriber
        )
    }

    func bestAvailableAudioFormat(
        compatibleWith modules: [any SpeechModule],
        considering inputFormat: AVAudioFormat
    ) async throws -> AVAudioFormat {
        guard let analysisFormat = await SpeechAnalyzer.bestAvailableAudioFormat(
            compatibleWith: modules,
            considering: inputFormat
        ) else {
            throw SpeechRecognitionError.audioEngineUnavailable
        }

        return analysisFormat
    }

    func prepareAnalyzer(
        modules: [any SpeechModule],
        analysisFormat: AVAudioFormat,
        contextualStrings: [String]
    ) async throws -> SpeechAnalyzer {
        if let installationRequest = try await AssetInventory.assetInstallationRequest(supporting: modules) {
            try await installationRequest.downloadAndInstall()
        }

        let context = AnalysisContext()
        context.contextualStrings[.general] = Array(contextualStrings.prefix(100))

        #if DEBUG
        print("[SpeechRecognitionService] contextualStrings count: \(context.contextualStrings[.general]?.count ?? 0)")
        #endif

        let analyzer = SpeechAnalyzer(modules: modules)
        try await analyzer.setContext(context)
        try await analyzer.prepareToAnalyze(in: analysisFormat)

        return analyzer
    }
}
