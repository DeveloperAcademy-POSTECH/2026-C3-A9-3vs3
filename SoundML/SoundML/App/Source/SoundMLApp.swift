//
//  SoundMLApp.swift
//  SoundML
//
//  Created by 백현진 on 5/25/26.
//

import SwiftUI
import SwiftData

@main
struct SoundMLApp: App {
    
    init() {
        PangyoDataManager.shared.initializePangyoWords()
    }
    
    var body: some Scene {
        WindowGroup {
            MainContainerView()
        }
        .modelContainer(for: SearchHistoryEntity.self)
    }
}
