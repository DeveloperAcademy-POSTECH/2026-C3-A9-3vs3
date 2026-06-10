import Foundation
import UserNotifications

struct LocalNotificationCenter {
    static let shared = LocalNotificationCenter()

    private let notificationCenter = UNUserNotificationCenter.current()
    private let dailyLearningIdentifier = "daily_pangyo_word_learning_notification"
    private let scheduledDayCount = 60
    private let notificationHour = 15
    private let notificationMinute = 0

    private init() {}

    func refreshDailyLearningNotificationIfNeeded() async -> Bool {
        let pendingRequests = await notificationCenter.pendingNotificationRequests()
        let scheduledRequestCount = pendingRequests.filter {
            $0.identifier.hasPrefix("\(dailyLearningIdentifier)_")
        }.count

        guard scheduledRequestCount >= scheduledDayCount / 2 else {
            return await scheduleDailyLearningNotification()
        }

        return true
    }

    func scheduleDailyLearningNotification() async -> Bool {
        do {
            let isAuthorized = try await requestAuthorizationIfNeeded()

            guard isAuthorized else {
                cancelDailyLearningNotification()
                return false
            }

            let words = PangyoDataManager.shared.pangyoWords.isEmpty
                ? DefaultPangyoWords.words
                : PangyoDataManager.shared.pangyoWords

            guard !words.isEmpty else {
                cancelDailyLearningNotification()
                return false
            }

            cancelDailyLearningNotification()

            let calendar = Calendar.current
            let firstNotificationDate = makeFirstNotificationDate(calendar: calendar)
            let scheduledWords = makeScheduledWords(from: words, count: scheduledDayCount)

            for (dayOffset, word) in scheduledWords.enumerated() {
                guard let notificationDate = calendar.date(
                    byAdding: .day,
                    value: dayOffset,
                    to: firstNotificationDate
                ) else {
                    continue
                }

                let content = UNMutableNotificationContent()
                content.title = "오늘의 판교어: \(word.word)"
                content.body = makeNotificationBody(for: word)
                content.sound = .default

                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: calendar.dateComponents(
                        [.year, .month, .day, .hour, .minute],
                        from: notificationDate
                    ),
                    repeats: false
                )
                let request = UNNotificationRequest(
                    identifier: notificationIdentifier(for: dayOffset),
                    content: content,
                    trigger: trigger
                )

                try await notificationCenter.add(request)
            }

            return true
        } catch {
            cancelDailyLearningNotification()
            return false
        }
    }

    func cancelDailyLearningNotification() {
        let identifiers = [dailyLearningIdentifier] + (0..<scheduledDayCount).map(notificationIdentifier)
        notificationCenter.removePendingNotificationRequests(withIdentifiers: identifiers)
        notificationCenter.removeDeliveredNotifications(withIdentifiers: identifiers)
    }

    private func makeFirstNotificationDate(calendar: Calendar) -> Date {
        let now = Date()
        let today = calendar.date(
            bySettingHour: notificationHour,
            minute: notificationMinute,
            second: 0,
            of: now
        ) ?? now

        if today > now {
            return today
        }

        return calendar.date(byAdding: .day, value: 1, to: today) ?? today
    }

    private func makeScheduledWords(
        from words: [PangyoWordDTO],
        count: Int
    ) -> [PangyoWordDTO] {
        var result: [PangyoWordDTO] = []

        while result.count < count {
            var shuffledWords = words.shuffled()

            if let lastWord = result.last,
               shuffledWords.first?.id == lastWord.id,
               shuffledWords.count > 1 {
                shuffledWords.swapAt(0, 1)
            }

            result.append(contentsOf: shuffledWords)
        }

        return Array(result.prefix(count))
    }

    private func makeNotificationBody(for word: PangyoWordDTO) -> String {
        let meaning = word.meanings.first ?? word.replacementWord
        return "\(meaning)이란 뜻이에요. \(word.dailySentence)"
    }

    private func notificationIdentifier(for dayOffset: Int) -> String {
        "\(dailyLearningIdentifier)_\(dayOffset)"
    }

    private func requestAuthorizationIfNeeded() async throws -> Bool {
        let settings = await notificationCenter.notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .denied:
            return false
        case .notDetermined:
            return try await notificationCenter.requestAuthorization(options: [.alert, .sound, .badge])
        @unknown default:
            return false
        }
    }
}
 
