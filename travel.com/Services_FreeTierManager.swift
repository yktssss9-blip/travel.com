// Services_FreeTierManager.swift
// travel.com

import Foundation

struct FreeTierManager {

    // returnDate >= today の旅行を「進行中」とみなしてカウント
    static func activeTripsCount(trips: [Trip]) -> Int {
        let today = Calendar.current.startOfDay(for: Date())
        return trips.filter { Calendar.current.startOfDay(for: $0.returnDate) >= today }.count
    }

    // 無料ユーザーは同時進行1件まで
    static func canAddTrip(trips: [Trip], isPremium: Bool) -> Bool {
        if isPremium { return true }
        return activeTripsCount(trips: trips) < 1
    }

    // 通知機能はプレミアムのみ
    static func canUseNotifications(isPremium: Bool) -> Bool {
        return isPremium
    }

    // パスポート管理機能はプレミアムのみ
    static func canUsePassportManager(isPremium: Bool) -> Bool {
        return isPremium
    }
}
