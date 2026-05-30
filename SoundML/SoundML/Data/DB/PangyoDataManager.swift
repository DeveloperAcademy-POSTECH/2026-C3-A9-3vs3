//
//  PangyoDataManager.swift
//  SoundML
//
//  Created by 한민주 on 5/30/26.
//

import Foundation

struct PangyoDataManager {
    
    /// 로컬 Bundle에서 PangyoWord.json 파일을 읽어와 [PangyoWord] 객체 배열로 디코딩합니다.
    static func loadPangyoWords() -> [PangyoWord] {
        guard let url = Bundle.main.url(forResource: "PangyoWord", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let words = try? JSONDecoder().decode([PangyoWord].self, from: data) else {
            return []
        }
        return words
    }
}
