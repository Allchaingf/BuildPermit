import SwiftUI
import UserNotifications

class NotificationsViewModel: ObservableObject {
    @AppStorage("notif_deadline") var deadlineNotifs: Bool = true
    @AppStorage("notif_warning") var warningNotifs: Bool = true
    @AppStorage("notif_weekly") var weeklyCheck: Bool = false
    @AppStorage("notif_days_before") var daysBefore: Int = 7

    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }

    func scheduleDeadlineNotification(title: String, body: String, date: Date, id: String) {
        guard deadlineNotifs else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.badge = 1

        let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func scheduleWeeklyCheck() {
        guard weeklyCheck else {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["weekly_check"])
            return
        }
        let content = UNMutableNotificationContent()
        content.title = "Weekly Document Check"
        content.body = "Review your permits and upcoming deadlines."
        content.sound = .default

        var components = DateComponents()
        components.weekday = 2 // Monday
        components.hour = 9
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly_check", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func cancelNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }

    func scheduleDocumentReminder(doc: BPDocument) {
        guard let expiry = doc.expiryDate, deadlineNotifs else { return }
        let reminderDate = expiry.addingTimeInterval(-Double(daysBefore) * 24 * 3600)
        guard reminderDate > Date() else { return }
        scheduleDeadlineNotification(
            title: "Document Expiring Soon",
            body: "\(doc.title) expires in \(daysBefore) days.",
            date: reminderDate,
            id: "doc_\(doc.id.uuidString)"
        )
    }

    func saveSettings() {
        if weeklyCheck { scheduleWeeklyCheck() } else {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["weekly_check"])
        }
    }
}
