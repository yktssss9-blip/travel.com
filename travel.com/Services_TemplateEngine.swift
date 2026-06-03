// Services_TemplateEngine.swift
// travel.com

import Foundation

struct TemplateEngine {

    // countryCode == templateId で照合し、isActive:true の項目のみ Todo を生成する
    static func generateTodos(
        countryCode: String,
        tripId: String,
        departureDate: Date,
        templates: [Template]
    ) -> [Todo] {
        guard let template = templates.first(where: { $0.templateId == countryCode }) else {
            return []
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let departure = calendar.startOfDay(for: departureDate)
        let daysRemaining = calendar.dateComponents([.day], from: today, to: departure).day ?? 0

        return template.activeItems.enumerated().map { index, item in
            let dueDate: Date
            if let days = item.processingDaysMax {
                dueDate = calendar.date(byAdding: .day, value: -days, to: departureDate) ?? departureDate
            } else {
                dueDate = departureDate
            }

            let notifResult = evaluateNotification(
                daysRemaining: daysRemaining,
                notifyDaysBefore: item.notifyDaysBefore,
                departureDate: departureDate
            )

            return Todo(
                id: UUID().uuidString,
                tripId: tripId,
                title: item.title,
                completed: false,
                dueDate: dueDate,
                notes: nil,
                sortOrder: index,
                isCustom: false,
                category: item.category,
                isOverdue: notifResult == .immediateOverdue
            )
        }
    }

    enum NotificationResult: Equatable {
        case schedule(Date)
        case immediateOverdue
        case none
    }

    static func evaluateNotification(
        daysRemaining: Int,
        notifyDaysBefore: Int?,
        departureDate: Date
    ) -> NotificationResult {
        guard let notifyDaysBefore else { return .none }

        if daysRemaining <= 0 {
            return .none
        } else if daysRemaining < notifyDaysBefore {
            return .immediateOverdue
        } else {
            let fireDate = Calendar.current.date(
                byAdding: .day,
                value: -notifyDaysBefore,
                to: departureDate
            ) ?? departureDate
            return .schedule(fireDate)
        }
    }
}
