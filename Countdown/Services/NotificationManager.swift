import Foundation
import UserNotifications

enum NotificationManager {
    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    /// 为一个事件安排提醒（提前 N 天，当天具体时刻可自定义）
    static func schedule(for event: Event) {
        cancel(for: event.id)
        guard event.remindDaysBefore >= 0 else { return }

        let center = UNUserNotificationCenter.current()
        let cal = Calendar.current
        let target = cal.startOfDay(for: event.displayDate)

        let remindDay = cal.date(byAdding: .day, value: -event.remindDaysBefore, to: target) ?? target
        var comps = cal.dateComponents([.year, .month, .day], from: remindDay)
        comps.hour = event.remindHour
        comps.minute = event.remindMinute
        guard let fireDate = cal.date(from: comps), fireDate > Date() else { return }

        let content = UNMutableNotificationContent()
        if event.remindDaysBefore == 0 {
            content.title = "今天：\(event.title)"
        } else {
            content.title = event.title
            let left = event.dayDifference
            content.body = left > 0 ? "还有 \(left) 天" : "就在今天"
        }
        content.sound = .default
        content.badge = 1

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: cal.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate),
            repeats: event.repeatYearly
        )
        let req = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)
        center.add(req)
    }

    static func cancel(for id: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }
}
