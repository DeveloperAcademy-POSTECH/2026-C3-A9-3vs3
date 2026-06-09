//
//  Throttler.swift
//  SoundML
//
//  Created by 백현진 on 6/9/26.
//

import Foundation

@MainActor
final class Throttler {
    private let interval: TimeInterval
    private var throttleTask: Task<Void, Never>?

    init(interval: TimeInterval) {
        self.interval = interval
    }

    func run(_ handler: @escaping @MainActor () -> Void) {
        guard throttleTask == nil else {
            return
        }

        handler()
        throttleTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(interval))

            guard !Task.isCancelled else {
                return
            }

            throttleTask = nil
        }
    }

    func cancel() {
        throttleTask?.cancel()
        throttleTask = nil
    }
}
