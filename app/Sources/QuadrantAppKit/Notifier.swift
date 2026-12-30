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
        return await question.answer(status: { await UNUserNotificationCenter.current().notificationSettings().authorizationStatus },
                                     request: { (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) == true })
    }

    @MainActor private let question = PermissionQuestion()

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
            guard await allowed() else { return await MainActor.run { self.onRefused?() } }
            let center = UNUserNotificationCenter.current()
            // CR-13: the bell has a sound; a Mac that allowed alerts only before gets the sound added without a question
            _ = try? await center.requestAuthorization(options: sound ? [.alert, .sound] : [.alert])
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

/// macOS reports `denied` from the moment its question shows until the user answers it. Everyone who asks in that
/// time waits for the one open question, so only a real refusal counts as off.
@MainActor final class PermissionQuestion {
    private var open: Task<Bool, Never>?

    func answer(status: @escaping @Sendable () async -> UNAuthorizationStatus, request: @escaping @Sendable () async -> Bool) async -> Bool {
        if let open { return await open.value }
        let task = Task {
            switch await status() {
            case .denied: return false
            case .notDetermined: return await request()
            default: return true
            }
        }
        open = task
        defer { open = nil }
        return await task.value
    }
}
