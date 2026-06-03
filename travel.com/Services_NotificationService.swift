// Services_NotificationService.swift
// travel.com

import Foundation
import UserNotifications

class NotificationService {

    static let shared = NotificationService()
    private init() {}

    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    // 出発N日前のスケジュール通知（カテゴリ: trip_reminder）
    func scheduleReminder(
        todo: Todo,
        departureDate: Date,
        notifyDaysBefore: Int
    ) {
        guard notifyDaysBefore >= 0 else { return }

        let triggerDate = Calendar.current.date(
            byAdding: .day,
            value: -notifyDaysBefore,
            to: Calendar.current.startOfDay(for: departureDate)
        ) ?? departureDate

        // 過去日時には通知をスケジュールしない
        guard triggerDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "旅行の準備リマインダー"
        content.body = notifyDaysBefore == 0
            ? "今日は出発日です。「\(todo.title)」の確認を忘れずに！"
            : "出発\(notifyDaysBefore)日前: 「\(todo.title)」を確認しましょう。"
        content.sound = .default
        content.categoryIdentifier = "trip_reminder"

        var components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)
        components.hour = 9
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let identifier = "trip_reminder_\(todo.tripId)_\(todo.id)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request)
    }

    // 期限切れToDoまとめ通知（カテゴリ: trip_overdue）
    func scheduleOverdueNotification(
        tripId: String,
        overdueCount: Int,
        daysRemaining: Int
    ) {
        guard overdueCount > 0 else { return }

        let content = UNMutableNotificationContent()
        content.title = "確認が必要な項目があります"
        content.body = "出発まで\(daysRemaining)日。確認が必要な項目が\(overdueCount)件あります。"
        content.sound = .default
        content.categoryIdentifier = "trip_overdue"

        // 即時通知（1秒後に発火）
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let identifier = "trip_overdue_\(tripId)"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        center.add(request)
    }

    // 旅行に紐づくすべての通知をキャンセル
    func cancelNotifications(for tripId: String) {
        center.getPendingNotificationRequests { requests in
            let identifiers = requests
                .map(\.identifier)
                .filter { $0.contains(tripId) }
            self.center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    // MARK: - Passport

    func schedulePassportReminders(expiryDate: Date) {
        let milestones: [(days: Int, label: String)] = [
            (365, "1年"),
            (180, "6ヶ月"),
            (90, "3ヶ月"),
        ]

        for milestone in milestones {
            guard let triggerDate = Calendar.current.date(
                byAdding: .day,
                value: -milestone.days,
                to: Calendar.current.startOfDay(for: expiryDate)
            ), triggerDate > Date() else { continue }

            let content = UNMutableNotificationContent()
            content.title = "パスポートの更新時期です"
            content.body = "有効期限まであと\(milestone.label)です。早めに更新手続きを行いましょう。"
            content.sound = .default
            content.categoryIdentifier = "passport_reminder"

            var components = Calendar.current.dateComponents([.year, .month, .day], from: triggerDate)
            components.hour = 9
            components.minute = 0
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

            let identifier = "passport_reminder_\(milestone.days)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }

    func cancelPassportNotifications() {
        let identifiers = ["passport_reminder_365", "passport_reminder_180", "passport_reminder_90"]
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}
