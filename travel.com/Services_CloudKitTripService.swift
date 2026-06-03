/*
 CloudKit セットアップ手順
 ==================================================
 1. Xcode → プロジェクトターゲット → Signing & Capabilities
    → "+ Capability" → "iCloud" を追加
    → "CloudKit" にチェックを入れる
    → Containers: "iCloud.com.[bundleId].travelprep" を追加
      （[bundleId] は例: com.example.travelcom など実際の Bundle Identifier に置換）

 2. CloudKit Dashboard (https://icloud.developer.apple.com/dashboard) を開く
    → 対象 Container を選択 → Schema → Record Types

 3. Record Type "trips" を作成し、以下フィールドを追加:
      - country_code : String
      - departure_date: Date/Time
      - return_date  : Date/Time

 4. "trips" の Indexes タブで以下を Queryable に設定:
      - recordName (デフォルト)
      - country_code
      - departure_date

 5. 変更を Deploy to Production（開発中は Development 環境で可）
 ==================================================
 */

@preconcurrency import CloudKit
import Foundation

enum CloudKitTripError: LocalizedError {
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

actor CloudKitTripService {
    private let database = CKContainer.default().privateCloudDatabase
    private static let recordType = "trips"

    // MARK: - Fetch

    func fetchTrips() async throws -> [Trip] {
        try await checkAccountStatus()

        let query = CKQuery(
            recordType: Self.recordType,
            predicate: NSPredicate(value: true)
        )
        query.sortDescriptors = [NSSortDescriptor(key: "departure_date", ascending: true)]

        do {
            let (matchResults, _) = try await database.records(matching: query)
            return matchResults.compactMap { _, result in
                guard let record = try? result.get() else { return nil }
                return Trip(from: record)
            }
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Save

    func saveTrip(_ trip: Trip) async throws {
        try await checkAccountStatus()

        let record: CKRecord
        if trip.id.isEmpty {
            record = CKRecord(recordType: Self.recordType)
        } else {
            let recordID = CKRecord.ID(recordName: trip.id)
            // 既存レコードの取得を試み、なければ新規作成
            record = (try? await database.record(for: recordID))
                ?? CKRecord(recordType: Self.recordType, recordID: recordID)
        }

        record["country_code"] = trip.countryCode as CKRecordValue
        record["departure_date"] = trip.departureDate as CKRecordValue
        record["return_date"] = trip.returnDate as CKRecordValue

        do {
            try await database.save(record)
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Delete

    func deleteTrip(recordName: String) async throws {
        try await checkAccountStatus()

        let recordID = CKRecord.ID(recordName: recordName)
        do {
            try await database.deleteRecord(withID: recordID)
        } catch let ckError as CKError {
            throw mapCKError(ckError)
        }
    }

    // MARK: - Helpers

    private func checkAccountStatus() async throws {
        let status = try await CKContainer.default().accountStatus()
        guard status == .available else {
            throw CloudKitTripError.notAuthenticated
        }
    }

    private func mapCKError(_ error: CKError) -> Error {
        switch error.code {
        case .notAuthenticated, .permissionFailure:
            return CloudKitTripError.notAuthenticated
        case .unknownItem:
            return CloudKitTripError.recordNotFound
        case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited:
            return CloudKitTripError.network(error)
        default:
            return CloudKitTripError.network(error)
        }
    }
}

// MARK: - CKRecord <-> Trip

private extension Trip {
    init?(from record: CKRecord) {
        guard
            let countryCode = record["country_code"] as? String,
            let departureDate = record["departure_date"] as? Date,
            let returnDate = record["return_date"] as? Date
        else { return nil }

        self.id = record.recordID.recordName
        self.countryCode = countryCode
        self.departureDate = departureDate
        self.returnDate = returnDate
    }
}
