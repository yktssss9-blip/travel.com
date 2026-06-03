// Models_Template.swift
// travel.com

import Foundation

struct Template: Identifiable, Hashable {
    var id: String { templateId }

    let templateId: String
    let title: String
    let requiredItems: [TemplateItem]
    let travelTips: [TravelTip]

    var activeItems: [TemplateItem] { requiredItems.filter { $0.isActive } }
    var inactiveItems: [TemplateItem] { requiredItems.filter { !$0.isActive } }
}

// MARK: - TravelTip

struct TravelTip: Identifiable, Hashable {
    let id: String
    let title: String
    let body: String
    let category: TravelTipCategory
    let officialURL: URL?
}

enum TravelTipCategory: String, Hashable {
    case money   = "money"
    case health  = "health"
    case luggage = "luggage"
    case other   = "other"

    var displayName: String {
        switch self {
        case .money:   return "費用・通貨"
        case .health:  return "健康・衛生"
        case .luggage: return "持ち物"
        case .other:   return "その他"
        }
    }

    var systemImageName: String {
        switch self {
        case .money:   return "yensign.circle.fill"
        case .health:  return "cross.case.fill"
        case .luggage: return "suitcase.fill"
        case .other:   return "info.circle.fill"
        }
    }
}
