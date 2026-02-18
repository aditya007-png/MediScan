import Foundation
import UserNotifications

@MainActor
final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Medication Reminders
    
    func scheduleReminder(for reminder: Reminder) {
        let content = UNMutableNotificationContent()
        content.title = "Medication Reminder"
        content.body = "Time to take your \(reminder.medicineName) (\(reminder.dosage))."
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: reminder.time)
        
        // Handling frequency
        var repeats = false
        if reminder.frequency == "Daily" {
            repeats = true
        }
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: repeats)
        let request = UNNotificationRequest(identifier: reminder.id.uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling reminder: \(error.localizedDescription)")
            }
        }
    }
    
    func cancelReminder(id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }
    
    // MARK: - Expiry Alerts
    
    func scheduleExpiryAlert(for item: MedicineExpiry) {
        // If it's already expired, don't schedule
        if item.isExpired { return }
        
        let content = UNMutableNotificationContent()
        content.title = "Medicine Expiring Soon"
        content.body = "Your \(item.medicineName) will expire on \(formatDate(item.expiryDate))."
        content.sound = .default
        
        // Schedule alert 1 day before expiry at 9:00 AM
        let calendar = Calendar.current
        guard let alertDate = calendar.date(byAdding: .day, value: -1, to: item.expiryDate) else { return }
        
        // If the alert date is in the past, schedule for 1 minute from now for demo purposes
        let finalDate = alertDate < Date() ? Date().addingTimeInterval(60) : alertDate
        
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: finalDate)
        if alertDate >= Date() {
            components.hour = 9
            components.minute = 0
        }
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: "expiry-\(item.id.uuidString)", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func cancelExpiryAlert(id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["expiry-\(id.uuidString)"])
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    // MARK: - Delegate Methods
    
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
