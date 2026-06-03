// Models_Trip.swift
// travel.com

import Foundation

/// アプリ内で使うTripドメインモデル（CloudKit trips CKRecord に対応）
struct Trip: Identifiable, Hashable {
    let id: String           // CKRecord の recordName
    let countryCode: String
    let departureDate: Date
    let returnDate: Date

    /// 今日から出発日までの残日数（負値の場合は出発済み）
    var daysUntilDeparture: Int {
        Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: departureDate)).day ?? 0
    }

    /// 出発済みかどうか
    var isDeparted: Bool {
        daysUntilDeparture <= 0
    }
}
