import Foundation
import UserNotifications

struct LocalNotificationCenter {
    static let shared = LocalNotificationCenter()

    private let notificationCenter = UNUserNotificationCenter.current()
    private let dailyLearningIdentifier = "daily_pangyo_word_learning_notification"

    private init() {}

    func scheduleDailyLearningNotification() async -> Bool {
        do {
            let isAuthorized = try await requestAuthorizationIfNeeded()

            guard isAuthorized else {
                cancelDailyLearningNotification()
                return false
            }

            let content = UNMutableNotificationContent()
            content.title = "오늘의 판교어: 아삽"
            content.body = "가능한 한 빨리 처리해야 할 때 쓰는 말이에요. 오늘 할 일은 아삽으로 끝내볼까요?"
            content.sound = .default

            var dateComponents = DateComponents()
            dateComponents.hour = 15
            dateComponents.minute = 00

            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let request = UNNotificationRequest(
                identifier: dailyLearningIdentifier,
                content: content,
                trigger: trigger
            )

            cancelDailyLearningNotification()
            try await notificationCenter.add(request)
            return true
        } catch {
            cancelDailyLearningNotification()
            return false
        }
    }

    func cancelDailyLearningNotification() {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [dailyLearningIdentifier])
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
 
