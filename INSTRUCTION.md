# Travel Preparation App — SwiftUI 実装指示書 v2

---

# 並列作業設計

本プロジェクトは以下の5チャットに分割して並列実装する。
各チャットは独立したコンテキストで動作するため、このセクションを必ず各チャットの冒頭に渡すこと。

```
【依存関係】

Chat 1（Foundation）
    ↓ 完了後に並列開始
    ├── Chat 2（Template Engine）
    ├── Chat 3（CloudKit）
    ├── Chat 4（UI）
    └── Chat 5（Premium）
        ↓ 全Chat完了後
    統合・結合テスト
```

| Chat | 担当領域 | 前提 |
|---|---|---|
| **Chat 1** | Foundation（プロジェクト基盤・全モデル定義・基本ナビ） | なし（最初に完了させる） |
| **Chat 2** | Template Engine（JSON取得・キャッシュ・Todo生成） | Chat 1 完了後 |
| **Chat 3** | CloudKit（trips・todos のCRUD・iCloud同期） | Chat 1 完了後 |
| **Chat 4** | UI（全画面・OrbitView・アニメーション） | Chat 1 完了後 |
| **Chat 5** | Premium（RevenueCat・通知・無料枠制御） | Chat 1 完了後 |

---

# 1. 技術スタック

| 項目 | 技術 |
|---|---|
| UI | SwiftUI |
| 状態管理 | ObservableObject / @StateObject |
| ローカルDB | SwiftData |
| クラウド同期 | CloudKit（Private Database） |
| サブスク管理 | RevenueCat |
| 通知 | UNUserNotificationCenter（ローカル通知のみ） |
| テンプレート取得 | GitHub Raw JSON |
| アーキテクチャ | MVVM + Service Layer |

---

# 2. Xcodeプロジェクト構成

```text
TravelPrepApp/
│
├── App/
│   ├── TravelPrepApp.swift
│   ├── RootTabView.swift
│   └── AppEnvironment.swift
│
├── Core/
│   ├── Constants/
│   │   ├── APIConstants.swift          // GitHub Raw URL定数
│   │   ├── NotificationConstants.swift // 通知ID・カテゴリ定数
│   │   └── FeatureFlags.swift          // 無料/有料機能フラグ
│   │
│   ├── Extensions/
│   │   ├── Date+Extensions.swift
│   │   ├── Color+Extensions.swift
│   │   └── View+Extensions.swift
│   │
│   ├── Utils/
│   │   ├── JSONLoader.swift            // Bundle fallback用
│   │   ├── Logger.swift
│   │   └── HapticManager.swift
│   │
│   └── DesignSystem/
│       ├── AppColors.swift
│       ├── AppTypography.swift
│       └── Components/
│
├── Models/
│   ├── Domain/                         // アプリ内で使うモデル
│   │   ├── Country.swift
│   │   ├── Template.swift
│   │   ├── TemplateItem.swift          // 仕様書第8章のフィールド定義に準拠
│   │   ├── Trip.swift
│   │   └── Todo.swift
│   │
│   ├── SwiftData/                      // ローカル永続化モデル
│   │   ├── CachedCountry.swift
│   │   ├── CachedTemplate.swift
│   │   ├── SDTrip.swift
│   │   └── SDTodo.swift
│   │
│   └── DTO/                            // JSON Decode用
│       ├── CountriesResponse.swift     // version, updated_at, countries[]
│       └── TemplatesResponse.swift     // version, updated_at, templates[]
│
├── Services/
│   ├── GitHub/
│   │   ├── GitHubTemplateService.swift
│   │   └── TemplateCacheService.swift
│   │
│   ├── CloudKit/
│   │   ├── CloudKitTripService.swift
│   │   ├── CloudKitTodoService.swift
│   │   └── CloudKitSyncService.swift
│   │
│   ├── RevenueCat/
│   │   ├── SubscriptionService.swift
│   │   └── EntitlementManager.swift
│   │
│   ├── Notifications/
│   │   ├── NotificationService.swift
│   │   └── NotificationScheduler.swift
│   │
│   └── TemplateEngine/
│       ├── TemplateResolver.swift
│       ├── TodoGenerator.swift
│       └── OverdueEvaluator.swift
│
├── ViewModels/
│   ├── Home/
│   ├── Country/
│   ├── Calendar/
│   ├── Todo/
│   └── Settings/
│
├── Views/
│   ├── Screens/
│   │   ├── Home/
│   │   ├── Country/
│   │   ├── Calendar/
│   │   ├── Todo/
│   │   └── Settings/
│   │
│   ├── Components/
│   │   ├── CountryFlagOrbit/           // 3D軌道UIコンポーネント
│   │   ├── TripCard/
│   │   ├── TodoCell/
│   │   ├── PremiumSheet/
│   │   └── EmptyStateView/
│   │
│   └── Sheets/
│       ├── AddTripSheet.swift
│       └── PremiumPaywallSheet.swift
│
└── Resources/
    ├── JSON/
    │   ├── countries.json              // GitHub Raw JSONのフォールバック
    │   └── templates.json
    │
    └── Assets.xcassets
```

---

# 3. データモデル定義

## TemplateItem（仕様書第8章に準拠）

```swift
struct TemplateItem: Codable, Identifiable {
    var id: String
    var title: String
    var description: String
    var category: String            // documents / money / health / luggage / other
    var officialURL: String?
    var costUSD: Double?
    var processingDaysMax: Int?
    var validityMonths: Int?
    var notifyDaysBefore: Int?      // 通知タイミング（出発N日前）
    var isActive: Bool              // falseなら非表示
    var inactiveReason: String?     // 非表示理由（開発者向けメモ）
}
```

## SDTodo（CloudKit保存スキーマ・仕様書第13章に準拠）

```swift
@Model
final class SDTodo {
    var recordName: String          // CloudKit recordName
    var tripRef: String             // → SDTrip.recordName
    var title: String
    var completed: Bool
    var dueDate: Date?
    var notes: String?              // ユーザーメモ
    var sortOrder: Int              // 表示順（昇順）
    var isCustom: Bool              // false: 自動生成 / true: ユーザー追加
    var category: String            // documents / money / health / luggage / other
    var isOverdue: Bool             // 登録時点で通知タイミングを過ぎていた場合true
}
```

## CountriesResponse / TemplatesResponse（DTOラッパー）

```swift
struct CountriesResponse: Codable {
    var version: String             // 例: "2026.06"
    var updatedAt: String           // 例: "2026-06-03"
    var countries: [Country]
}

struct TemplatesResponse: Codable {
    var version: String
    var updatedAt: String
    var templates: [Template]
}
```

---

# 4. GitHub Raw JSON キャッシュ戦略

## 起動フロー

```text
App Launch
↓
fetchRemoteJSON()（timeout: 5秒）
↓
成功 → version比較
  remote.version != local.version → SwiftDataに保存 → UI更新
  remote.version == local.version → SwiftDataキャッシュをそのまま使用

失敗
↓
SwiftDataキャッシュ存在する → キャッシュ使用
SwiftDataキャッシュなし    → Bundle JSON使用
```

## 実装ポイント

```swift
actor TemplateCacheService {
    func fetch() async throws -> (CountriesResponse, TemplatesResponse) {
        // timeout: 5秒
        // async/await
        // decode失敗時は throw → caller側でfallback処理
    }
}
```

## GitHubリポジトリ構成

```text
/data
  countries.json   // CountriesResponse形式
  templates.json   // TemplatesResponse形式
```

## キャッシュ更新判定

```swift
if remote.version != cachedVersion {
    // SwiftDataを上書き更新
}
```

---

# 5. Template Engine

## TodoGenerator ロジック

```text
country_code
↓
template_id を取得
↓
required_items を展開
↓
isActive == true のみ対象
↓
Todo生成 + 通知タイミング評価（OverdueEvaluator）
```

## OverdueEvaluator（仕様書第14章に準拠）

```swift
func evaluate(daysRemaining: Int, notifyDaysBefore: Int?) -> OverdueResult {
    guard let days = notifyDaysBefore else { return .noNotification }
    if daysRemaining >= days  { return .scheduleAt(departureDate - days) }
    if daysRemaining > 0      { return .immediateOverdue }
    return .noNotification
}

enum OverdueResult {
    case scheduleAt(Date)       // 通常スケジュール
    case immediateOverdue       // isOverdue: true → まとめて即時通知
    case noNotification         // 出発済み or 通知設定なし
}
```

## is_active: false の表示（仕様書B案）

isActive が false の TemplateItem は TodoList に表示するが：
- グレーアウト表示
- チェック不可（タップ無効）
- 「現在は不要」ラベルを付与
- セクションを分けて最下部に配置

---

# 6. CloudKit セットアップ

## 6-1 Capability追加

```text
Xcode → Signing & Capabilities → + Capability → iCloud
☑ CloudKit にチェック
Container: iCloud.com.yourapp.travelprep
```

## 6-2 Record Type スキーマ（CloudKit Dashboard）

### trips

| フィールド | 型 |
|---|---|
| country_code | String |
| departure_date | Date/Time |
| return_date | Date/Time |

### todos（仕様書第13章の全フィールドを含む）

| フィールド | 型 |
|---|---|
| trip_ref | Reference |
| title | String |
| completed | Int64 |
| due_date | Date/Time |
| notes | String |
| sort_order | Int64 |
| is_custom | Int64 |
| category | String |
| is_overdue | Int64 |

## 6-3 保存先

```swift
CKContainer.default().privateCloudDatabase
```

---

# 7. RevenueCat セットアップ

## 7-1 SPM追加

```text
https://github.com/RevenueCat/purchases-ios
```

## 7-2 初期化

```swift
// TravelPrepApp.swift
Purchases.configure(withAPIKey: "appl_xxxxx")
```

## 7-3 Entitlement設定

```text
entitlement ID: "premium"
product: 年額 ¥480（7日間無料トライアル付き）
```

## 7-4 判定

```swift
let isPremium = customerInfo.entitlements["premium"]?.isActive == true
```

## 7-5 無料枠制御（同時進行旅行1件制限）

```swift
// 旅行追加ボタンタップ時
func handleAddTrip() {
    let activeTrips = trips.filter { $0.returnDate >= Date() }
    if activeTrips.count >= 1 && !isPremium {
        showPremiumPaywall = true   // プレミアムプロンプトを表示
        return
    }
    showAddTripSheet = true
}
```

## 7-6 プレミアムプロンプト表示トリガー

以下のいずれかをタップしたときに `PremiumPaywallSheet` を表示する：
- 2件目の旅行追加ボタン
- 通知設定のトグル（無料ユーザー）
- （Phase 2）カスタムTodo追加ボタン

---

# 8. 通知実装方針

## 通知種別

```text
trip_reminder  : 出発N日前のスケジュール通知
trip_overdue   : ギリギリ登録時のまとめ即時通知
```

## スケジュール通知

```swift
UNCalendarNotificationTrigger(
    dateMatching: Calendar.current.dateComponents(
        [.year, .month, .day, .hour],
        from: departureDate.addingTimeInterval(-days * 86400)
    ),
    repeats: false
)
```

## overdue即時通知（まとめて1件）

```swift
// isOverdue: true のTodoが1件以上あるとき
// トリップ登録直後に1件だけ送信
let content = UNMutableNotificationContent()
content.title = "出発まで\(daysRemaining)日です"
content.body = "確認が必要な項目が\(overdueCount)件あります"
let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
```

---

# 9. Orbit UI 実装方針

## コンポーネント構成

```text
CountryOrbitView
├── GlobeView（中央固定）
└── ForEach(countries) → OrbitFlagView（各国旗）
```

## 36カ国の配置計算

```swift
// 36カ国を10°間隔で均等配置
let angleStep = 360.0 / 36.0   // = 10°
let angle = angleStep * Double(index) + rotationAngle  // 回転オフセット加算

let x = cos(radians(angle)) * horizontalRadius
let y = sin(radians(angle)) * verticalRadius   // 楕円で奥行き感

// sin値で奥行きを表現（-1.0〜1.0）
let sinValue = sin(radians(angle))
let scale   = 0.5 + 0.5 * normalize(sinValue)   // 奥: 0.5 手前: 1.0
let opacity = sinValue < -0.3 ? 0.0              // 地球儀の裏: 非表示
            : 0.3 + 0.7 * normalize(sinValue)    // 側面〜手前: フェードイン
let zIndex  = sinValue                           // 手前が地球儀の上
```

## 自動回転 + スワイプ操作（仕様書に準拠）

```swift
@State private var rotationAngle: Double = 0
@State private var dragOffset: Double = 0
@State private var isUserInteracting: Bool = false

// 自動回転（50秒/周）
var autoRotationAnimation: Animation {
    .linear(duration: 50).repeatForever(autoreverses: false)
}

// DragGesture（スワイプ操作）
.gesture(DragGesture()
    .onChanged { value in
        isUserInteracting = true
        dragOffset = value.translation.width * 0.5
    }
    .onEnded { value in
        let velocity = value.predictedEndTranslation.width * 0.3
        withAnimation(.easeOut(duration: 0.8)) {
            rotationAngle += dragOffset + velocity
        }
        dragOffset = 0
        // 2秒後に自動回転を再開
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isUserInteracting = false
        }
    }
)
```

## 表示仕様まとめ

| 項目 | 値 |
|---|---|
| 国数 | 36カ国 |
| 間隔 | 10°（均等） |
| 同時に見える数 | 手前3〜4カ国 |
| 自動回転速度 | 50秒/周 |
| スワイプ操作 | あり（慣性あり） |
| 自動回転再開 | スワイプ終了2秒後 |
| タップ可能 | 手前の明確に見えている国旗のみ |

---

# 10. UIコンポーネント分割

## HomeView

```text
HomeView
├── SearchBar
├── CountryOrbitView
│   ├── GlobeView
│   └── OrbitFlagView × 36
├── TripListSection
│   └── TripCard × n
└── EmptyStateView（旅行0件時）
    └── 「国旗をタップして旅行を追加してみよう」
```

## CountryDetailView

```text
CountryDetailView
├── CountryHeader（国旗 + 国名）
├── ActiveItemSection（isActive: true）
│   └── TemplateItemCard × n
├── InactiveItemSection（isActive: false）
│   └── TemplateItemCard（グレーアウト + 「現在は不要」）
├── AddTripButton
│   └── → AddTripSheet（日程入力）
│       └── 2件目の場合 → PremiumPaywallSheet
└── DisclaimerText（免責表示）
```

## CalendarView

```text
CalendarView
├── CalendarHeader（月移動）
├── CalendarGrid
│   └── DayCell（notify_days_beforeから算出した期限バッジ表示）
└── DueTodoList（選択日のTodo一覧）
```

## TodoView

```text
TodoView
├── TripSegmentTabs（旅行ごとのタブ）
├── DaysRemainingBanner（出発まで○日）
├── TodoCategorySection × category数
│   └── TodoCell（チェック・グレーアウト）
└── InactiveTodoSection（「現在は不要」）
```

## SettingsView

```text
SettingsView
├── SubscriptionStatusCard
├── NotificationSettings（プレミアムのみ有効）
├── RestorePurchaseButton
└── AppInfoSection（バージョン・免責）
```

## PremiumPaywallSheet

```text
PremiumPaywallSheet（ボトムシート）
├── キャッチコピー
├── 特典リスト（通知・複数旅行・履歴）
├── 「7日間無料で試す」ボタン
└── 「あとで」リンク
```

---

# 11. SwiftData セットアップ

```swift
// TravelPrepApp.swift
.modelContainer(for: [
    CachedCountry.self,
    CachedTemplate.self,
    SDTrip.self,
    SDTodo.self
])
```

---

# 12. MVVM責務

| 層 | 責務 |
|---|---|
| View | UIのみ。ロジックなし |
| ViewModel | 状態管理・非同期呼び出し・UIイベント処理 |
| Service | GitHub API・CloudKit・RevenueCat・通知 |
| Engine | Todo生成・overdue評価・テンプレート解決 |

MVPでは **MVVM + Service** で十分。Repository Patternは後回し。

---

# 13. 各チャットへの作業指示

## Chat 1 — Foundation（最初に完了させること）

**担当：** プロジェクト基盤・全モデル定義・TabView

**作業内容：**
1. Xcodeプロジェクトを本指示書の構成通りにフォルダ作成
2. 全Domainモデル（Country / Template / TemplateItem / Trip / Todo）を実装
3. 全SwiftDataモデル（CachedCountry / CachedTemplate / SDTrip / SDTodo）を実装
4. 全DTOモデル（CountriesResponse / TemplatesResponse）を実装
5. RootTabView（ホーム・カレンダー・Todo・設定の4タブ）を実装
6. AppEnvironment（全Serviceを保持するEnvironmentObject）を実装
7. Bundle fallback用JSONLoader を実装
8. countries.json / templates.json をBundleに同梱（本指示書の仕様書に定義済みの36カ国・10テンプレートのデータ）

**完了条件：** ビルドが通り、TabViewが表示される。

---

## Chat 2 — Template Engine

**担当：** GitHub JSON取得・キャッシュ・Todo生成

**前提：** Chat 1完了後に開始。

**作業内容：**
1. `GitHubTemplateService`（URLSession + async/await + timeout 5秒）
2. `TemplateCacheService`（actor。version比較・SwiftDataへの保存）
3. `TemplateResolver`（country_code → template_id → required_items）
4. `TodoGenerator`（isActive: trueのみ展開・notifyDaysBeforeを付与）
5. `OverdueEvaluator`（daysRemaining と notifyDaysBeforeを比較してOverdueResult返却）
6. 起動フローの実装（Remote → Cache → Bundle の優先順）

**完了条件：** 国コードを渡すとTodoの配列が返ってくる。

---

## Chat 3 — CloudKit

**担当：** trips・todosのCRUD・iCloud同期

**前提：** Chat 1完了後に開始。

**作業内容：**
1. CloudKit Dashboardで Record Type（trips / todos）をスキーマ通り作成
2. `CloudKitTripService`（CRUD + iCloud同期）
3. `CloudKitTodoService`（CRUD + iCloud同期）
4. `CloudKitSyncService`（起動時に全データをSwiftDataと同期）
5. エラーハンドリング（未ログイン・ネットワークなし）

**完了条件：** 旅行を登録・削除でき、別デバイスで同期が確認できる。

---

## Chat 4 — UI

**担当：** 全画面・OrbitView・アニメーション

**前提：** Chat 1完了後に開始（Chat 2のデータなしでもモックで進める）。

**作業内容：**
1. `CountryOrbitView`（36カ国旗・3D楕円軌道・自動回転50秒・スワイプ操作）
2. `HomeView`（SearchBar + OrbitView + TripListSection + EmptyState）
3. `CountryDetailView`（isActive: true / false の分離表示・AddTripButton）
4. `AddTripSheet`（日程入力ボトムシート）
5. `CalendarView`（notify_days_beforeから算出した期限バッジ）
6. `TodoView`（旅行タブ・カテゴリ別リスト・isOverdueバッジ）
7. `SettingsView`
8. `PremiumPaywallSheet`（ボトムシート）

**完了条件：** 全画面がモックデータで表示される。

---

## Chat 5 — Premium Features

**担当：** RevenueCat・通知・無料枠制御

**前提：** Chat 1完了後に開始。

**作業内容：**
1. RevenueCatのSPM追加・初期化
2. `SubscriptionService`（購入・リストア・エンタイトルメント確認）
3. `EntitlementManager`（isPremiumフラグをアプリ全体に配信）
4. 無料枠制御（同時進行旅行1件制限のチェックロジック）
5. `NotificationService`（権限リクエスト・通知スケジュール登録・キャンセル）
6. `NotificationScheduler`（trip_reminder / trip_overdueの2種別）
7. PremiumPaywallSheetのRevenueCat連携

**完了条件：** サブスク購入・通知スケジュール登録が動作する。

---

# 14. MVP完成優先順位

## 最優先（Phase 1）

1. Foundation（Chat 1）
2. Template Engine（Chat 2）
3. Todo生成
4. 基本UI（Chat 4）
5. CloudKit（Chat 3）
6. 通知（Chat 5）
7. RevenueCat（Chat 5）

## 後回しOK（Phase 2以降）

- カスタムTodo追加（プレミアム）
- 過去の旅行履歴（プレミアム）
- Orbit UIのアニメーション最適化
- Sherpa API連携
- OCR・パスポート期限検知
- AI通知強化
