# travel.com — Claude Code 作業ガイド

## プロジェクト概要

海外旅行の準備（ビザ・書類・荷物など）をTodoで管理するiOSアプリ。

- **対象OS**: iOS 17以上
- **技術スタック**: SwiftUI + SwiftData + CloudKit + RevenueCat
- **アーキテクチャ**: MVVM + Service Layer

## ファイル配置ルール

Swiftファイルはすべて以下のフォルダに**フラット**に置く：

```
/Users/yukichi/Life is Tech/travel.com/travel.com/
```

Xcodeは `PBXFileSystemSynchronizedRootGroup` を使用しており、このフォルダにファイルを置くだけで自動認識される。サブフォルダは不要。

### ファイル命名規則（プレフィックス）

| プレフィックス | 役割 |
|---|---|
| `App_` | エントリポイント・ルートView |
| `Models_` | ドメインモデル（struct） |
| `SwiftData_` | SwiftData永続化モデル（@Model） |
| `DTO_` | JSON Decode用DTO |
| `Services_` | CloudKit・GitHub・通知などのService |
| `Views_` | SwiftUI View |
| `Constants_` | 定数定義 |
| `Utils_` | ユーティリティ |

## 現在実装済みのファイル一覧

```
App_AppEnvironment.swift
App_RootTabView.swift
Constants_APIConstants.swift
DTO_CountriesResponse.swift
DTO_TemplatesResponse.swift
Models_Country.swift
Models_Template.swift
Models_TemplateItem.swift
Models_Todo.swift
Models_Trip.swift
Services_CloudKitTodoService.swift
Services_CloudKitTripService.swift
Services_FreeTierManager.swift
Services_GitHubTemplateService.swift
Services_NotificationService.swift
Services_SubscriptionService.swift
Services_TemplateCacheService.swift
Services_TemplateEngine.swift
SwiftData_CachedCountry.swift
SwiftData_CachedTemplate.swift
SwiftData_SDTodo.swift
SwiftData_SDTrip.swift
Utils_JSONLoader.swift
Views_AddTripSheet.swift
Views_CalendarView.swift
Views_CountryDetailView.swift
Views_CountryOrbitView.swift
Views_HomeView.swift
Views_PremiumPaywallSheet.swift
Views_SettingsView.swift
Views_TodoDetailView.swift
Views_TodoView.swift
countries.json
templates.json
```

## 作業上の注意

- ファイルを編集する前に必ず `Read` ツールで内容を確認すること
- 複数チャットで同じファイルを同時編集しない（競合する）
- 現在はモックデータで動作しており、実データ連携はまだ
- 詳細仕様は `/Users/yukichi/Life is Tech/travel.com/SPEC.md` を参照
- 実装指示書は `/Users/yukichi/Life is Tech/travel.com/INSTRUCTION.md` を参照

## 完了条件（必須）

コードを変更・追加したあとは、必ず以下のコマンドでビルドを実行し、成功を確認すること。

```bash
xcodebuild -project "/Users/yukichi/Life is Tech/travel.com/travel.com.xcodeproj" -scheme "travel.com" -destination "generic/platform=iOS Simulator" build 2>&1 | grep -E "BUILD SUCCEEDED|BUILD FAILED|error:"
```

ビルドエラーが出た場合はエラー内容を確認して修正し、再ビルドすること。

### よくあるビルドエラーと対処

| エラー | 原因 | 対処 |
|---|---|---|
| Extra argument in call | struct に `= nil` デフォルト値の stored property があり、memberwise init に含まれない | 明示的な `init` を struct 本体に定義し `= nil` をデフォルト引数にする |
| Call to main actor-isolated initializer | CloudKit の `CKRecord` が `@MainActor` 属性を持つ | `@preconcurrency import CloudKit` を使う |
| Main actor-isolated static property cannot be accessed | Actor から `@MainActor` なプロパティにアクセスしている | `nonisolated(unsafe) static let` にする |
