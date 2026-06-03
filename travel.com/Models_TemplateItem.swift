// Models_TemplateItem.swift
// travel.com

import Foundation

/// テンプレートの各チェック項目（第8章フィールド定義に準拠）
struct TemplateItem: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let category: TodoCategory
    let officialURL: URL?
    let costUSD: Double?
    let processingDaysMax: Int?
    let validityMonths: Int?
    let notifyDaysBefore: Int?
    let requiredDocuments: [String]?
    let isActive: Bool
    let inactiveReason: String?

    init(
        id: String,
        title: String,
        description: String,
        category: TodoCategory,
        officialURL: URL?,
        costUSD: Double?,
        processingDaysMax: Int?,
        validityMonths: Int?,
        notifyDaysBefore: Int?,
        requiredDocuments: [String]? = nil,
        isActive: Bool,
        inactiveReason: String?
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.category = category
        self.officialURL = officialURL
        self.costUSD = costUSD
        self.processingDaysMax = processingDaysMax
        self.validityMonths = validityMonths
        self.notifyDaysBefore = notifyDaysBefore
        self.requiredDocuments = requiredDocuments
        self.isActive = isActive
        self.inactiveReason = inactiveReason
    }
}

/// Todoカテゴリ（SPEC.md 第13章に定義）
enum TodoCategory: String, CaseIterable, Hashable {
    case documents = "documents"
    case money     = "money"
    case health    = "health"
    case luggage   = "luggage"
    case other     = "other"

    var displayName: String {
        switch self {
        case .documents: return "書類"
        case .money:     return "費用"
        case .health:    return "健康"
        case .luggage:   return "荷物"
        case .other:     return "その他"
        }
    }

    var systemImageName: String {
        switch self {
        case .documents: return "doc.text"
        case .money:     return "yensign.circle"
        case .health:    return "cross.case"
        case .luggage:   return "suitcase"
        case .other:     return "ellipsis.circle"
        }
    }
}
