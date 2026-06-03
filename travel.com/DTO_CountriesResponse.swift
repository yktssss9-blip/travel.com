// DTO_CountriesResponse.swift
// travel.com

import Foundation

/// countries.json のルートオブジェクト（SPEC.md 第13章に準拠）
struct CountriesResponse: Decodable {
    let version: String
    let updatedAt: String
    let countries: [CountryDTO]

    enum CodingKeys: String, CodingKey {
        case version
        case updatedAt = "updated_at"
        case countries
    }
}

/// countries.json の各Countryオブジェクト
struct CountryDTO: Decodable {
    let countryCode: String
    let countryNameJa: String
    let templateId: String

    enum CodingKeys: String, CodingKey {
        case countryCode   = "country_code"
        case countryNameJa = "country_name_ja"
        case templateId    = "template_id"
    }

    /// ドメインモデルに変換
    func toCountry() -> Country {
        Country(countryCode: countryCode, countryNameJa: countryNameJa, templateId: templateId)
    }

    /// SwiftDataキャッシュモデルに変換
    func toCachedCountry() -> CachedCountry {
        CachedCountry(countryCode: countryCode, countryNameJa: countryNameJa, templateId: templateId)
    }
}
