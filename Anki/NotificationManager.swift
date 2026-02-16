import Foundation
import UserNotifications

final class NotificationManager {
    private var lastNotifiedAt: TimeInterval = 0
    private let minInterval: TimeInterval = 0.75

    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    func notify(title: String, body: String) {
        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastNotifiedAt >= minInterval else { return }
        lastNotifiedAt = now

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )
        UNUserNotificationCenter.current().add(request)
    }
}
