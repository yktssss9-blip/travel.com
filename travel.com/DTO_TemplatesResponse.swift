// DTO_TemplatesResponse.swift
// travel.com

import Foundation

struct TemplatesResponse: Decodable {
    let version: String
    let updatedAt: String
    let templates: [TemplateDTO]

    enum CodingKeys: String, CodingKey {
        case version
        case updatedAt = "updated_at"
        case templates
    }
}

struct TemplateDTO: Decodable {
    let templateId: String
    let title: String
    let requiredItems: [TemplateItemDTO]
    let travelTips: [TravelTipDTO]

    enum CodingKeys: String, CodingKey {
        case templateId    = "template_id"
        case title
        case requiredItems = "required_items"
        case travelTips    = "travel_tips"
    }

    func toTemplate() -> Template {
        Template(
            templateId: templateId,
            title: title,
            requiredItems: requiredItems.map { $0.toTemplateItem() },
            travelTips: travelTips.map { $0.toTravelTip() }
        )
    }

    func toCachedTemplate() -> CachedTemplate? {
        guard let itemsData = try? JSONEncoder().encode(requiredItems),
              let tipsData  = try? JSONEncoder().encode(travelTips) else { return nil }
        return CachedTemplate(
            templateId: templateId,
            title: title,
            requiredItemsJSON: itemsData,
            travelTipsJSON: tipsData
        )
    }
}

// MARK: - TravelTipDTO

struct TravelTipDTO: Codable {
    let id: String
    let title: String
    let body: String
    let category: String
    let officialURL: String?

    enum CodingKeys: String, CodingKey {
        case id, title, body, category
        case officialURL = "official_url"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id          = try c.decode(String.self, forKey: .id)
        title       = try c.decode(String.self, forKey: .title)
        body        = try c.decode(String.self, forKey: .body)
        category    = try c.decode(String.self, forKey: .category)
        officialURL = try c.decodeIfPresent(String.self, forKey: .officialURL)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id,          forKey: .id)
        try c.encode(title,       forKey: .title)
        try c.encode(body,        forKey: .body)
        try c.encode(category,    forKey: .category)
        try c.encodeIfPresent(officialURL, forKey: .officialURL)
    }

    func toTravelTip() -> TravelTip {
        TravelTip(
            id: id,
            title: title,
            body: body,
            category: TravelTipCategory(rawValue: category) ?? .other,
            officialURL: officialURL.flatMap { URL(string: $0) }
        )
    }
}

// MARK: - TemplateItemDTO

struct TemplateItemDTO: Codable {
    let id: String
    let title: String
    let description: String
    let category: String
    let officialURL: String?
    let costUSD: Double?
    let processingDaysMax: Int?
    let validityMonths: Int?
    let notifyDaysBefore: Int?
    let requiredDocuments: [String]?
    let isActive: Bool
    let inactiveReason: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case category
        case officialURL        = "official_url"
        case costUSD            = "cost_usd"
        case processingDaysMax  = "processing_days_max"
        case validityMonths     = "validity_months"
        case notifyDaysBefore   = "notify_days_before"
        case requiredDocuments  = "required_documents"
        case isActive           = "is_active"
        case inactiveReason     = "inactive_reason"
    }

    func toTemplateItem() -> TemplateItem {
        TemplateItem(
            id: id,
            title: title,
            description: description,
            category: TodoCategory(rawValue: category) ?? .other,
            officialURL: officialURL.flatMap { URL(string: $0) },
            costUSD: costUSD,
            processingDaysMax: processingDaysMax,
            validityMonths: validityMonths,
            notifyDaysBefore: notifyDaysBefore,
            requiredDocuments: requiredDocuments,
            isActive: isActive,
            inactiveReason: inactiveReason
        )
    }
}
