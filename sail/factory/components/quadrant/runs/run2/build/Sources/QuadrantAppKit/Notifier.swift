import Foundation
import UserNotifications

/// The three quiet system notifications (D36); a click opens My day. In test mode they are lines of a record file.
final class Notifier: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    private let seams: Seams
    @MainActor var onClick: (@MainActor @Sendable () -> Void)?

    init(seams: Seams) {
        self.seams = seams
        super.init()
        if !seams.isTest, Bundle.main.bundleIdentifier != nil { UNUserNotificationCenter.current().delegate = self }
    }

    func send(title: String, body: String, key: String) {
        seams.record("notifications.jsonl", ["kind": "notification", "title": title, "body": body, "sound": false, "key": key])
        guard !seams.isTest, Bundle.main.bundleIdentifier != nil else { return }
        Task {
            let center = UNUserNotificationCenter.current()
            guard (try? await center.requestAuthorization(options: [.alert])) == true else { return }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = nil
            try? await center.add(UNNotificationRequest(identifier: key, content: content, trigger: nil))
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async { await MainActor.run { onClick?() } }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { [.banner, .list] }
}
