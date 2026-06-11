//
//  PangyoDataManager.swift
//  SoundML
//
//  Created by 한민주 on 5/30/26.
//

import Foundation

final class PangyoDataManager {
    
    static let shared = PangyoDataManager()
    
    private(set) var pangyoWords: [PangyoWordDTO] = []
    private(set) var sortedPangyoWords: [PangyoWordDTO] = []
    
    private init() {}
    
    func initializePangyoWords() {
        guard let url = Bundle.main.url(forResource: "PangyoWord", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let decodedWords = try? JSONDecoder().decode([PangyoWordDTO].self, from: data) else {
            return
        }
        
        self.pangyoWords = decodedWords
        self.sortedPangyoWords = Self.sortForDictionary(decodedWords)
    }

    static func sortForDictionary(_ words: [PangyoWordDTO]) -> [PangyoWordDTO] {
        words.sorted {
            $0.word.localizedStandardCompare($1.word) == .orderedAscending
        }
    }
}
