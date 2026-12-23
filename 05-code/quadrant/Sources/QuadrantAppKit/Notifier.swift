import Foundation
import UserNotifications

/// The three quiet system notifications (D36); a click opens My day. In test mode they are lines of a record file;
/// with `QUADRANT_NOTIFICATION_LOG` they are recorded and posted as usual (E10).
final class Notifier: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    private let seams: Seams
    @MainActor var onClick: (@MainActor @Sendable () -> Void)?
    /// Called when macOS does not let Quadrant show notifications (switched off in System Settings).
    @MainActor var onRefused: (@MainActor @Sendable () -> Void)?

    /// Whether notifications may be shown now; true in test mode, where nothing is posted.
    func allowed() async -> Bool {
        guard posts, Bundle.main.bundleIdentifier != nil else { return true }
        let center = UNUserNotificationCenter.current()
        switch await center.notificationSettings().authorizationStatus {
        case .denied: return false
        case .notDetermined: return (try? await center.requestAuthorization(options: [.alert, .sound])) == true
        default: return true
        }
    }

    init(seams: Seams) {
        self.seams = seams
        super.init()
        if posts, Bundle.main.bundleIdentifier != nil { UNUserNotificationCenter.current().delegate = self }
    }

    private var posts: Bool { !seams.isTest || seams.value("QUADRANT_NOTIFICATION_LOG") != nil }

    func send(title: String, body: String, key: String, sound: Bool = false) {
        seams.record("notifications.jsonl", ["kind": "notification", "title": title, "body": body, "sound": sound, "key": key])
        seams.record(in: "QUADRANT_NOTIFICATION_LOG", ["id": key, "title": title, "body": body, "sound": sound])
        guard posts, Bundle.main.bundleIdentifier != nil else { return }
        Task {
            let center = UNUserNotificationCenter.current()
            // CR-13: the bell has a sound, so sound is asked for too; a refusal is told to the model
            guard (try? await center.requestAuthorization(options: sound ? [.alert, .sound] : [.alert])) == true else {
                await MainActor.run { self.onRefused?() }
                return
            }
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = sound ? .default : nil
            try? await center.add(UNNotificationRequest(identifier: key, content: content, trigger: nil))
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async { await MainActor.run { onClick?() } }
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { [.banner, .list] }
}
