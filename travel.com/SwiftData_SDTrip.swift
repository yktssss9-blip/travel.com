// SwiftData_SDTrip.swift
// travel.com
//
// NOTE: ユーザーデータの正本はCloudKit Private DBに保存する。
// SDTripはCloudKitとのローカル同期用キャッシュとして使用する。

import Foundation
import SwiftData

@Model
final class SDTrip {
    /// CloudKit recordName（UUID文字列）
    @Attribute(.unique) var recordName: String
    var countryCode: String
    var departureDate: Date
    var returnDate: Date

    @Relationship(deleteRule: .cascade, inverse: \SDTodo.trip)
    var todos: [SDTodo] = []

    init(recordName: String, countryCode: String, departureDate: Date, returnDate: Date) {
        self.recordName = recordName
        self.countryCode = countryCode
        self.departureDate = departureDate
        self.returnDate = returnDate
    }

    /// ドメインモデルに変換
    func toTrip() -> Trip {
        Trip(
            id: recordName,
            countryCode: countryCode,
            departureDate: departureDate,
            returnDate: returnDate
        )
    }
}
