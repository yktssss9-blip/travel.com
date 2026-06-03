// SwiftData_SDTodo.swift
// travel.com
//
// NOTE: ユーザーデータの正本はCloudKit Private DBに保存する。
// SDTodoはCloudKitとのローカル同期用キャッシュとして使用する。

import Foundation
import SwiftData

@Model
final class SDTodo {
    /// CloudKit recordName（UUID文字列）
    @Attribute(.unique) var recordName: String
    var trip: SDTrip?
    var title: String
    var completed: Bool
    var dueDate: Date
    var notes: String?
    var sortOrder: Int
    /// false: テンプレート由来 / true: ユーザー追加（プレミアム機能）
    var isCustom: Bool
    var categoryRawValue: String
    /// 登録時点で通知タイミングを過ぎていた場合 true
    var isOverdue: Bool

    init(
        recordName: String,
        title: String,
        completed: Bool = false,
        dueDate: Date,
        notes: String? = nil,
        sortOrder: Int,
        isCustom: Bool = false,
        category: TodoCategory,
        isOverdue: Bool = false
    ) {
        self.recordName = recordName
        self.title = title
        self.completed = completed
        self.dueDate = dueDate
        self.notes = notes
        self.sortOrder = sortOrder
        self.isCustom = isCustom
        self.categoryRawValue = category.rawValue
        self.isOverdue = isOverdue
    }

    var category: TodoCategory {
        TodoCategory(rawValue: categoryRawValue) ?? .other
    }

    /// ドメインモデルに変換
    func toTodo() -> Todo {
        Todo(
            id: recordName,
            tripId: trip?.recordName ?? "",
            title: title,
            completed: completed,
            dueDate: dueDate,
            notes: notes,
            sortOrder: sortOrder,
            isCustom: isCustom,
            category: category,
            isOverdue: isOverdue
        )
    }
}
