// Models_Todo.swift
// travel.com

import Foundation

/// アプリ内で使うTodoドメインモデル（CloudKit todos CKRecord に対応）
struct Todo: Identifiable, Hashable {
    let id: String           // CKRecord の recordName
    let tripId: String       // trip_ref の recordName
    let title: String
    var completed: Bool
    let dueDate: Date?
    var notes: String?
    let sortOrder: Int
    let isCustom: Bool       // false: テンプレート由来 / true: ユーザー追加
    let category: TodoCategory
    let isOverdue: Bool      // 登録時点で通知タイミングを過ぎていた場合 true
}
