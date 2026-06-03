/*
 CloudKit セットアップ手順
 ==================================================
 1. Xcode → プロジェクトターゲット → Signing & Capabilities
    → "+ Capability" → "iCloud" を追加（未追加の場合）
    → "CloudKit" にチェックを入れる
    → Containers: "iCloud.com.[bundleId].travelprep" を指定

 2. CloudKit Dashboard (https://icloud.developer.apple.com/dashboard) を開く
    → 対象 Container を選択 → Schema → Record Types

 3. Record Type "todos" を作成し、以下フィールドを追加:
      - trip_ref    : Reference  （List タイプ以外、deleteSelf アクション推奨）
      - title       : String
      - completed   : Int(64)    （0 = false, 1 = true）
      - due_date    : Date/Time  （optional）
      - notes       : String     （optional）
      - sort_order  : Int(64)
      - is_custom   : Int(64)    （0 = false, 1 = true）
      - category    : String
      - is_overdue  : Int(64)    （0 = false, 1 = true）

 4. "todos" の Indexes タブで以下を Queryable に設定:
      - recordName (デフォルト)
      - trip_ref
      - sort_order

 5. 変更を Deploy to Production（開発中は Development 環境で可）
 ==================================================
 */

@preconcurrency import CloudKit
import Foundation

enum CloudKitTodoError: LocalizedError {
    case notAuthenticated
    case recordNotFound
    case invalidRecord
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "iCloud にサインインしていません。設定アプリでサインインしてください。"
        case .recordNotFound:
            return "指定されたレコードが見つかりませんでした。"
        case .invalidRecord:
            return "レコードのデータ形式が不正です。"
        case .network(let error):
            return "ネットワークエラー: \(error.localizedDescription)"
        }
    }
}

actor CloudKitTodoService {
    private let database = CKContainer.default().privateCloudDatabase
    private static let recordType = "todos"

    // MARK: - Fetch

    func fetchTodos(tripRecordName: String) async throws -> [Todo] {
        try await checkAccountStatus()

        let tripRecordID = CKRecord.ID(recordName: tripRecordName)
        let tripReference = CKRecord.Reference(recordID: tripRecordID, action: .none)
        let predicate = NSPredicate(format: "trip_ref == %@", tripReference)

        let query = CKQuery(recordType: Self.recordType, predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "sort_order", ascending: true)]

        do {
            let (matchResults, _) = try await database.records(matching: query)
            return matchResults.compactMap { _, result in
                guard let record = try? result.get() else { return nil }
                return Todo(from: record)
            }
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Save (新規作成)

    func saveTodo(_ todo: Todo) async throws {
        try await checkAccountStatus()

        let record: CKRecord
        if todo.id.isEmpty {
            record = CKRecord(recordType: Self.recordType)
        } else {
            let recordID = CKRecord.ID(recordName: todo.id)
            record = (try? await database.record(for: recordID))
                ?? CKRecord(recordType: Self.recordType, recordID: recordID)
        }

        applyFields(todo, to: record)

        do {
            try await database.save(record)
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Update

    func updateTodo(_ todo: Todo) async throws {
        try await checkAccountStatus()
        guard !todo.id.isEmpty else { throw CloudKitTodoError.invalidRecord }

        let recordID = CKRecord.ID(recordName: todo.id)
        do {
            let record = try await database.record(for: recordID)
            applyFields(todo, to: record)
            try await database.save(record)
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Delete

    func deleteTodo(recordName: String) async throws {
        try await checkAccountStatus()

        let recordID = CKRecord.ID(recordName: recordName)
        do {
            try await database.deleteRecord(withID: recordID)
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Helpers

    private func applyFields(_ todo: Todo, to record: CKRecord) {
        let tripRecordID = CKRecord.ID(recordName: todo.tripId)
        record["trip_ref"] = CKRecord.Reference(recordID: tripRecordID, action: .deleteSelf)
        record["title"] = todo.title as CKRecordValue
        record["completed"] = (todo.completed ? 1 : 0) as CKRecordValue
        record["sort_order"] = todo.sortOrder as CKRecordValue
        record["is_custom"] = (todo.isCustom ? 1 : 0) as CKRecordValue
        record["category"] = todo.category.rawValue as CKRecordValue
        record["is_overdue"] = (todo.isOverdue ? 1 : 0) as CKRecordValue

        if let dueDate = todo.dueDate {
            record["due_date"] = dueDate as CKRecordValue
        } else {
            record["due_date"] = nil
        }

        if let notes = todo.notes {
            record["notes"] = notes as CKRecordValue
        } else {
            record["notes"] = nil
        }
    }

    private func checkAccountStatus() async throws {
        let status = try await CKContainer.default().accountStatus()
        guard status == .available else {
            throw CloudKitTodoError.notAuthenticated
        }
    }

    private func mapCKError(_ error: CKError) -> Error {
        switch error.code {
        case .notAuthenticated, .permissionFailure:
            return CloudKitTodoError.notAuthenticated
        case .unknownItem:
            return CloudKitTodoError.recordNotFound
        case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited:
            return CloudKitTodoError.network(error)
        default:
            return CloudKitTodoError.network(error)
        }
    }
}

// MARK: - CKRecord <-> Todo

private extension Todo {
    init?(from record: CKRecord) {
        guard
            let tripRef = record["trip_ref"] as? CKRecord.Reference,
            let title = record["title"] as? String,
            let completedInt = record["completed"] as? Int64,
            let sortOrder = record["sort_order"] as? Int64,
            let isCustomInt = record["is_custom"] as? Int64,
            let category = record["category"] as? String,
            let isOverdueInt = record["is_overdue"] as? Int64
        else { return nil }

        self.id = record.recordID.recordName
        self.tripId = tripRef.recordID.recordName
        self.title = title
        self.completed = completedInt != 0
        self.sortOrder = Int(sortOrder)
        self.isCustom = isCustomInt != 0
        self.category = TodoCategory(rawValue: category) ?? .other
        self.isOverdue = isOverdueInt != 0
        self.dueDate = record["due_date"] as? Date
        self.notes = record["notes"] as? String
    }
}
