// SwiftData_CachedTemplate.swift
// travel.com

import Foundation
import SwiftData

/// GitHub Raw JSONから取得したTemplateデータのSwiftDataキャッシュ
@Model
final class CachedTemplate {
    @Attribute(.unique) var templateId: String
    var title: String
    /// TemplateItem配列をJSON文字列としてシリアライズして保存
    var requiredItemsJSON: Data
    var travelTipsJSON: Data
    var cachedAt: Date

    init(templateId: String, title: String, requiredItemsJSON: Data, travelTipsJSON: Data = Data("[]".utf8)) {
        self.templateId = templateId
        self.title = title
        self.requiredItemsJSON = requiredItemsJSON
        self.travelTipsJSON = travelTipsJSON
        self.cachedAt = Date()
    }

    func toTemplate() -> Template? {
        guard let items = try? JSONDecoder().decode([TemplateItemDTO].self, from: requiredItemsJSON) else {
            return nil
        }
        let tips = (try? JSONDecoder().decode([TravelTipDTO].self, from: travelTipsJSON)) ?? []
        return Template(
            templateId: templateId,
            title: title,
            requiredItems: items.map { $0.toTemplateItem() },
            travelTips: tips.map { $0.toTravelTip() }
        )
    }
}
