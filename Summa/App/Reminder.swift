import Foundation
import UserNotifications

/// The daily reminder: one local notification that repeats at the chosen time.
enum Reminder {
    static let identifier = "daily-reminder"

    /// Turns the reminder on or off. Returns false when it was asked to turn on
    /// but the reader has not allowed notifications.
    static func set(on: Bool, at time: Date) async -> Bool {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard on else { return true }
        var allowed = false
        do {
            allowed = try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            print("😡 ERROR: Could not ask for permission to send notifications. \(error.localizedDescription)")
        }
        guard allowed else { return false }
        let content = UNMutableNotificationContent()
        content.title = "Summa"
        content.body = "Today's reading is waiting."
        content.sound = .default
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: true)
        do {
            try await center.add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
            return true
        } catch {
            print("😡 ERROR: Could not schedule the daily reminder. \(error.localizedDescription)")
            return false
        }
    }
}
