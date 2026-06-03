// Services_PassportManager.swift
// travel.com

import Foundation

@Observable
final class PassportManager {

    private static let storageKey = "passport_expiry_timestamp"

    var expiryDate: Date? {
        didSet {
            UserDefaults.standard.set(expiryDate?.timeIntervalSince1970 ?? 0, forKey: Self.storageKey)
            scheduleNotifications()
        }
    }

    init() {
        let ts = UserDefaults.standard.double(forKey: Self.storageKey)
        expiryDate = ts > 0 ? Date(timeIntervalSince1970: ts) : nil
    }

    var daysUntilExpiry: Int? {
        guard let date = expiryDate else { return nil }
        let today = Calendar.current.startOfDay(for: Date())
        let expiry = Calendar.current.startOfDay(for: date)
        return Calendar.current.dateComponents([.day], from: today, to: expiry).day
    }

    func clear() {
        expiryDate = nil
        NotificationService.shared.cancelPassportNotifications()
    }

    private func scheduleNotifications() {
        NotificationService.shared.cancelPassportNotifications()
        guard let date = expiryDate else { return }
        NotificationService.shared.schedulePassportReminders(expiryDate: date)
    }
}
