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
    var body: some Scene {
        WindowGroup {
            MainContainerView()
        }
        .modelContainer(for: SearchHistoryEntity.self)
    }
}
