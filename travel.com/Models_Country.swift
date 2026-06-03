// Models_Country.swift
// travel.com

import Foundation

/// アプリ内で使うCountryドメインモデル
struct Country: Identifiable, Hashable {
    /// country_code がIDとなる（例: "USA", "France"）
    var id: String { countryCode }

    let countryCode: String
    let countryNameJa: String
    let templateId: String
}
