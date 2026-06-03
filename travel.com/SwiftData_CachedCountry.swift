// SwiftData_CachedCountry.swift
// travel.com

import Foundation
import SwiftData

/// GitHub Raw JSONから取得したCountryデータのSwiftDataキャッシュ
@Model
final class CachedCountry {
    @Attribute(.unique) var countryCode: String
    var countryNameJa: String
    var templateId: String
    var cachedAt: Date

    init(countryCode: String, countryNameJa: String, templateId: String) {
        self.countryCode = countryCode
        self.countryNameJa = countryNameJa
        self.templateId = templateId
        self.cachedAt = Date()
    }

    /// ドメインモデルに変換
    func toCountry() -> Country {
        Country(countryCode: countryCode, countryNameJa: countryNameJa, templateId: templateId)
    }
}
