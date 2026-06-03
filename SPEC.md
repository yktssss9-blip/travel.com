# 旅行前Todo管理アプリ 仕様書 v4

> v3からの主な変更：バックエンドをSupabase→CloudKitに変更、ビジネスモデル章を追加

---

# 1. アプリ概要

## アプリコンセプト

海外旅行前に必要な入国準備・渡航確認事項を、日本人向けにTodo形式で整理・管理できるiPhoneアプリ。

---

# 2. ビジネスモデル

## 課金モデル

年額サブスクリプション（¥480/年）＋ 7日間無料トライアル

## 無料枠

| 機能 | 無料 | プレミアム |
|---|---|---|
| 渡航先選択・Todo自動生成 | ◎ | ◎ |
| Todo手動チェック | ◎ | ◎ |
| 同時進行中の旅行登録数 | 1件まで | 無制限 |
| 通知・リマインダー | ✕ | ◎ |
| カスタムTodo追加 | ✕ | ◎ |
| 過去の旅行履歴 | ✕ | ◎ |

## サブスク管理

RevenueCatを使用。プレミアム判定はRevenueCatのエンタイトルメントを唯一の情報源とする。CloudKitにプレミアムフラグは保存しない。

```text
アプリ起動
↓
RevenueCat でエンタイトルメント確認
↓
premium: active  → 全機能解放
premium: inactive → 無料枠制限を適用
```

## インフラコスト

| サービス | 費用 |
|---|---|
| CloudKit | 無料 |
| RevenueCat | 無料（〜$2,500 MRR） |
| Apple Developer Program | ¥12,900/年 |

---

# 4. アプリの立ち位置

## 目指さないもの

- 入国保証
- ビザ判定保証
- 法律的保証
- 航空会社レベルの正確性
- ビザ申請代行

## 目指すもの

- 海外旅行前の不安軽減
- 準備忘れ防止
- Todo整理
- 日本語での分かりやすい導線
- 旅行前準備の一元管理

---

# 5. 設計思想

## 「国管理」ではなく「制度管理」

本アプリは、国ごとの個別管理ではなく「入国制度Template」を中心に構成する。

---

# 6. 管理対象国

## 北米
- アメリカ
- カナダ

## ヨーロッパ（シェンゲン）
- フランス / イタリア / スペイン / ドイツ / オランダ
- ベルギー / オーストリア / ポルトガル / ギリシャ / チェコ / スイス

## UK
- イギリス

## オセアニア
- オーストラリア
- ニュージーランド

## 東アジア
- 韓国 / 台湾 / 香港 / 中国

## 東南アジア
- タイ / シンガポール / ベトナム / インドネシア / フィリピン / マレーシア / カンボジア

## 南アジア
- インド / スリランカ / モルディブ

## 中東・アフリカ
- UAE / エジプト

## 中南米
- メキシコ

## その他
- トルコ / グアム（USA Template適用）/ ハワイ（USA Template適用）

---

# 7. 制度Template一覧

| template_id   | 対応制度            |
| ------------- | --------------- |
| schengen      | シェンゲン / ETIAS   |
| esta          | ESTA            |
| canada_eta    | Canada eTA      |
| uk_eta        | UK ETA          |
| australia_eta | Australia ETA   |
| nzeta         | New Zealand ETA |
| korea         | 韓国              |
| asean_simple  | ASEAN簡易         |
| evisa         | eVisa系          |
| china         | 中国ビザ            |

---

# 8. TemplateItem フィールド定義

required_items は以下のオブジェクトの配列とする。

| フィールド | 型 | 必須 | 説明 |
|---|---|---|---|
| `id` | string | ◎ | 項目の識別子（snake_case） |
| `title` | string | ◎ | 表示タイトル |
| `description` | string | ◎ | ユーザー向け説明文 |
| `category` | string | ◎ | documents / money / health / luggage / other |
| `official_url` | string? | - | 公式サイトURL |
| `cost_usd` | number? | - | 申請費用（USD） |
| `processing_days_max` | int? | - | 最大処理日数の目安 |
| `validity_months` | int? | - | 有効期限（月数） |
| `notify_days_before` | int? | - | 出発何日前に通知するか。nullの場合は通知なし |
| `is_active` | boolean | ◎ | falseの場合Todoに表示しない |
| `inactive_reason` | string? | - | 非表示理由（開発者向けメモ） |

---

# 9. 制度Template設計

## schengen

```json
{
  "template_id": "schengen",
  "required_items": [
    {
      "id": "etias_confirmation",
      "title": "ETIAS確認",
      "description": "EU圏への渡航前にETIASの取得が必要です。",
      "category": "documents",
      "official_url": null,
      "cost_usd": 7,
      "processing_days_max": null,
      "validity_months": 36,
      "notify_days_before": null,
      "is_active": false,
      "inactive_reason": "未開始（2026年時点で運用前）"
    },
    {
      "id": "schengen_90_180_rule",
      "title": "90/180ルール確認",
      "description": "シェンゲン圏への滞在は180日間のうち90日以内です。過去の滞在日数を確認してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 30,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_validity",
      "title": "パスポート残存確認",
      "description": "出国予定日から3ヶ月以上の有効期限が必要です。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "hotel_address",
      "title": "ホテル住所確認",
      "description": "入国審査で滞在先の住所を求められます。ホテル名・住所をメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## esta

```json
{
  "template_id": "esta",
  "required_items": [
    {
      "id": "esta_application",
      "title": "ESTA申請",
      "description": "出発前にESTA申請が必要です。有効なESTA（2年間有効）がない場合は出発72時間前までに申請してください。費用：$21。",
      "category": "documents",
      "official_url": "https://esta.cbp.dhs.gov",
      "cost_usd": 21,
      "processing_days_max": 3,
      "validity_months": 24,
      "notify_days_before": 30,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "stay_address_confirmation",
      "title": "滞在先住所確認",
      "description": "入国審査で滞在先の住所を求められます。ホテル名・住所をメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## canada_eta

```json
{
  "template_id": "canada_eta",
  "required_items": [
    {
      "id": "canada_eta_application",
      "title": "カナダeTA確認",
      "description": "カナダへの航空渡航前にeTA（電子渡航認証）の取得が必要です。航空券購入前に申請してください。費用：CAD $7。",
      "category": "documents",
      "official_url": null,
      "cost_usd": 7,
      "processing_days_max": 3,
      "validity_months": 60,
      "notify_days_before": 60,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "flight_ticket_confirmation",
      "title": "航空券確認",
      "description": "eTA取得時に使用したパスポートと同じパスポートで搭乗することを確認してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 60,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## uk_eta

```json
{
  "template_id": "uk_eta",
  "required_items": [
    {
      "id": "uk_eta_application",
      "title": "UK ETA確認",
      "description": "イギリスへの渡航前にUK ETA（電子渡航認証）の取得が必要です。出発14日前までに申請してください。費用：£20。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": 3,
      "validity_months": 24,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "stay_address_confirmation",
      "title": "滞在先住所確認",
      "description": "入国審査で滞在先の住所を求められます。ホテル名・住所をメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## australia_eta

```json
{
  "template_id": "australia_eta",
  "required_items": [
    {
      "id": "australia_eta_application",
      "title": "オーストラリアETA確認",
      "description": "オーストラリアへの渡航前にETA（電子渡航認証）の取得が必要です。公式アプリ（Australian ETA）から申請してください。費用：AUD $20。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": 1,
      "validity_months": 12,
      "notify_days_before": 7,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "entry_info_confirmation",
      "title": "持ち込み制限確認",
      "description": "オーストラリア入国時の持ち込み制限（食品・動植物等）を事前に確認してください。申告漏れは高額罰金の対象になります。",
      "category": "other",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## nzeta

```json
{
  "template_id": "nzeta",
  "required_items": [
    {
      "id": "nzeta_application",
      "title": "NZeTA確認",
      "description": "ニュージーランドへの渡航前にNZeTA（電子渡航認証）の取得が必要です。処理に最大72時間かかるため、出発7日前までに申請してください。費用：NZD $17（アプリ）＋観光税NZD $100。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": 3,
      "validity_months": 24,
      "notify_days_before": 7,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "stay_address_confirmation",
      "title": "滞在先住所確認",
      "description": "入国審査で滞在先の住所を求められます。ホテル名・住所をメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## korea

```json
{
  "template_id": "korea",
  "required_items": [
    {
      "id": "k_eta_confirmation",
      "title": "K-ETA確認",
      "description": "韓国入国にK-ETAが必要です。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": null,
      "is_active": false,
      "inactive_reason": "日本人向けK-ETA免除措置実施中（2023年〜）。再開時にis_activeをtrueに変更すること"
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。残存期間が短い場合は早めに更新してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "hotel_address",
      "title": "ホテル住所確認",
      "description": "入国審査で滞在先の住所を求められる場合があります。ホテル名・住所をメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## asean_simple

```json
{
  "template_id": "asean_simple",
  "required_items": [
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。多くの国で入国時から6ヶ月以上の残存期間が必要です。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "digital_arrival_card",
      "title": "デジタル入国カード申請",
      "description": "多くの国でデジタル入国カードの事前申請が必要です。タイ（TDAC）・シンガポール（SGAC）・マレーシア（MDAC）は入国72時間〜3日前までにオンライン申請してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 3,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "hotel_address",
      "title": "ホテル住所確認",
      "description": "入国審査・デジタル入国カード記入でホテルの住所が必要です。事前にメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## evisa

```json
{
  "template_id": "evisa",
  "required_items": [
    {
      "id": "evisa_application",
      "title": "eVisa申請",
      "description": "渡航前にeVisa（電子ビザ）の申請が必要です。処理に最大7営業日かかる場合があります。出発14日前までに申請してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": 7,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。入国時から6ヶ月以上の残存期間が必要な国が多いです。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "application_info_save",
      "title": "eVisa承認書の保存",
      "description": "eVisa承認書をスマートフォンまたは印刷物で保存してください。入国審査で提示を求められます。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 7,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

## china

```json
{
  "template_id": "china",
  "required_items": [
    {
      "id": "china_visa_confirmation",
      "title": "ビザ確認",
      "description": "中国への渡航前にビザの取得が必要です。渡航目的に応じた種別のビザを中国ビザ申請サービスセンターで申請してください。処理：通常4営業日。出発1ヶ月前を目安に申請してください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": 7,
      "validity_months": null,
      "notify_days_before": 30,
      "is_active": false,
      "inactive_reason": "日本人向けビザ免除措置実施中（30日以内・2026年12月末まで）。措置終了時にis_activeをtrueに変更すること"
    },
    {
      "id": "passport_confirmation",
      "title": "パスポート残存確認",
      "description": "出発日に有効なパスポートを所持していることを確認してください。入国時から6ヶ月以上の残存期間が必要です。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 90,
      "is_active": true,
      "inactive_reason": null
    },
    {
      "id": "stay_address_confirmation",
      "title": "滞在先住所確認",
      "description": "入国審査で滞在先の住所を求められます。ホテル名・住所をメモしておいてください。",
      "category": "documents",
      "official_url": null,
      "cost_usd": null,
      "processing_days_max": null,
      "validity_months": null,
      "notify_days_before": 14,
      "is_active": true,
      "inactive_reason": null
    }
  ]
}
```

---

# 10. Country-Template Mapping

| country     | template      |
| ----------- | ------------- |
| France      | schengen      |
| Italy       | schengen      |
| Spain       | schengen      |
| Germany     | schengen      |
| Netherlands | schengen      |
| Belgium     | schengen      |
| Austria     | schengen      |
| Portugal    | schengen      |
| Greece      | schengen      |
| Czech       | schengen      |
| Switzerland | schengen      |
| USA         | esta          |
| Guam        | esta          |
| Canada      | canada_eta    |
| UK          | uk_eta        |
| Australia   | australia_eta |
| NewZealand  | nzeta         |
| Korea       | korea         |
| Taiwan      | asean_simple  |
| HongKong    | asean_simple  |
| Thailand    | asean_simple  |
| Singapore   | asean_simple  |
| Philippines | asean_simple  |
| Malaysia    | asean_simple  |
| Vietnam     | evisa         |
| Indonesia   | evisa         |
| UAE         | asean_simple  |
| Turkey      | asean_simple  |
| China       | china         |
| Hawaii      | esta          |
| India       | evisa         |
| Maldives    | asean_simple  |
| Egypt       | evisa         |
| Cambodia    | evisa         |
| SriLanka    | evisa         |
| Mexico      | asean_simple  |

---

# 11. システム構成

```text
SwiftUI App
↓                     ↓                        ↓
CloudKit              GitHub Raw JSON           アプリ内バンドル
Private DB            （countries / templates） （フォールバック用）
（trips / todos）      ↓（起動時に取得）          ↓（オフライン時）
↓                     ↓                        ↓
              SwiftData（ローカルキャッシュ）
                        ↓
                  Template Engine
                        ↓
                   Todo Generator
```

- ユーザーデータ（trips・todos）はCloudKit Private Databaseに保存し、iCloud経由でデバイス間同期
- テンプレートデータ（countries・templates）はGitHub Raw JSONから起動時に取得し、SwiftDataにキャッシュ
- オフライン時はSwiftDataキャッシュ → アプリ内バンドルJSONの順にフォールバック
- 開発者がGitHubにPushするだけでApp Store審査なしに全ユーザーへ即時反映

---

# 12. 使用技術

| 項目               | 技術                                    |
| ---------------- | ------------------------------------- |
| Frontend         | SwiftUI                               |
| ユーザーデータ          | CloudKit（iCloud）                      |
| テンプレートデータ        | GitHub Raw JSON（リモート取得）               |
| テンプレートフォールバック   | アプリ内バンドル（JSON）                        |
| ローカルキャッシュ        | SwiftData                             |
| Auth             | Apple ID（iCloud）                      |
| Notification     | APNs                                  |
| サブスク管理           | RevenueCat                            |
| テンプレート管理         | GitHub Push（即時反映・App Store不要）         |

---

# 13. データ設計

## GitHub Raw JSON ― 開発者管理・全ユーザー共通

GitHubリポジトリの `/data` ディレクトリに配置し、Raw URLでアプリから取得する。
アプリ内バンドルに同じファイルを同梱し、オフライン時のフォールバックとして使用する。

### countries.json

| フィールド           | 型      |
| --------------- | ------ |
| version         | String | ← 例：`"2026.06"` 更新履歴の追跡に使用 |
| updated_at      | String | ← 例：`"2026-06-03"` |
| countries       | [Country] |

#### Country オブジェクト

| フィールド           | 型      |
| --------------- | ------ |
| country_code    | String |
| country_name_ja | String |
| template_id     | String |

### templates.json

| フィールド          | 型       |
| -------------- | ------- |
| version        | String  | ← 例：`"2026.06"` |
| updated_at     | String  |
| templates      | [Template] |

#### Template オブジェクト

| フィールド          | 型       |
| -------------- | ------- |
| template_id    | String  |
| title          | String  |
| required_items | [TemplateItem] |

※ TemplateItemの構造は第8章のフィールド定義に従う

### キャッシュ戦略

```text
アプリ起動
↓
GitHub Raw JSONをfetch（タイムアウト：5秒）
↓
成功：取得したJSONをSwiftDataにキャッシュ → 使用
失敗：SwiftDataキャッシュが存在する → キャッシュを使用
失敗：キャッシュもない → アプリ内バンドルJSONを使用
```

---

## CloudKit Private Database ― ユーザーごと・iCloud同期

### trips（CKRecord）

| フィールド          | CloudKit型        |
| -------------- | ---------------- |
| recordName     | String（自動生成）     |
| country_code   | String           |
| departure_date | Date             |
| return_date    | Date             |

### todos（CKRecord）

| フィールド      | CloudKit型                    | 説明 |
| ---------- | ---------------------------- | --- |
| recordName | String（自動生成）                 | |
| trip_ref   | Reference（→ trips）           | |
| title      | String                       | |
| completed  | Int64（0: false / 1: true）    | |
| due_date   | Date                         | |
| notes      | String?                      | ユーザーのメモ |
| sort_order | Int64                        | 表示順序（昇順） |
| is_custom   | Int64（0: 自動生成 / 1: ユーザー追加） | テンプレート由来かユーザー追加か |
| category    | String                       | 書類 / 費用 / 健康 / 荷物 / その他 |
| is_overdue  | Int64（0: false / 1: true）   | トリップ登録時点で通知タイミングを過ぎていた場合1 |

---

### category の定義値

| 値 | 説明 | 例 |
|---|---|---|
| `documents` | 書類・申請系 | ESTA申請、パスポート確認 |
| `money` | 費用・お金系 | 両替、クレジットカード確認 |
| `health` | 健康・保険系 | 海外旅行保険、ワクチン |
| `luggage` | 荷物系 | スーツケース、充電器 |
| `other` | その他 | カスタムTodo |

テンプレートの各 `TemplateItem` には対応する `category` を付与する（第8章参照）。

---

# 14. Todo生成ロジック

## フロー

```text
渡航先選択
↓
country取得
↓
template取得
↓
required_itemsのうちis_active: trueのみ展開
↓
Todo生成（各Todoに通知タイミング評価を実施）
```

## 通知タイミング評価ロジック

トリップ登録時に `days_remaining = departure_date - today` を計算し、各Todoについて以下を評価する。

```text
① days_remaining >= notify_days_before
   → 通常スケジュール
     （departure_date - notify_days_before の日時に通知を予約）

② 0 < days_remaining < notify_days_before
   → is_overdue: 1 を付与
     → まとめて即時通知を1件送信
        「出発まで○日。確認が必要な項目が○件あります」
     → アプリ内Todo一覧に「今すぐ確認」バッジを表示

③ days_remaining <= 0
   → 通知しない（出発済み）
```

## 即時通知の仕様

- 複数のis_overdue Todoが存在しても通知は1件にまとめる
- 通知本文：「出発まで○日です。確認が必要な項目が○件あります」
- タップで該当トリップのTodo一覧へ遷移する

---

# 15. UI設計方針

## UIの目的

「安心感」を提供する。

## タブ構成

| タブ | アイコン | 役割 |
|---|---|---|
| ホーム | 🏠 | 地球儀・国検索・旅行記録 |
| カレンダー | 📅 | 期限をカレンダーで確認 |
| Todo | ✅ | 旅行ごとのTodoリスト |
| 設定 | ⚙️ | アカウント・通知・サブスク管理 |

---

## 画面設計

### ① ホーム画面

```
┌─────────────────────────┐
│ 🔍  国を検索...          │  ← 国名で検索
├─────────────────────────┤
│      🇫🇷    🇺🇸          │
│   🇰🇷         🇹🇭        │  ← 国旗アイコンが
│        🌍              │     地球儀の周りを
│   🇦🇺         🇬🇧        │     同じ大きさで回転
│      🇮🇹    🇸🇬          │  ← タップで国情報へ
├─────────────────────────┤
│  旅行記録               │  ← 過去・未来すべて表示
│ ┌─────────────────────┐ │
│ │ 🇦🇺 オーストラリア   │ │
│ │ 8/15 〜 8/25        │ │
│ │ ✅ 3 / 5 完了        │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 🇫🇷 フランス         │ │
│ │ 12/20 〜 1/5        │ │
│ └─────────────────────┘ │
├─────────────────────────┤
│  🏠    📅    ✅    ⚙️  │
└─────────────────────────┘
```

**旅行が0件のとき（初回起動）：**

```
┌─────────────────────────┐
│ 🔍  国を検索...          │
├─────────────────────────┤
│      🇫🇷    🇺🇸          │
│   🇰🇷         🇹🇭        │
│        🌍              │
│   🇦🇺         🇬🇧        │
│      🇮🇹    🇸🇬          │
├─────────────────────────┤
│                         │
│  国旗をタップして         │
│  旅行を追加してみよう     │  ← 空の状態ガイド
│                         │
├─────────────────────────┤
│  🏠    📅    ✅    ⚙️  │
└─────────────────────────┘
```

**実装方針：**

地球儀を中心に36カ国の国旗アイコンが3D楕円軌道を周回する。SceneKitは使わずSwiftUIの演算で奥行きを再現する。

```
配置：
- 36カ国を軌道上に均等配置（間隔 = 360° ÷ 36 = 10°）
- 一度に手前に見える国旗：3〜4カ国（正面±15°〜20°の範囲）

各国旗の位置パラメータ t（0〜360°）から以下を計算：
x       = cos(t) × 横半径
y       = sin(t) × 縦半径（楕円で奥行き感を演出）
scale   = 0.5 + 0.5 × normalize(sin(t))   // 奥：0.5 手前：1.0
opacity = 0.0（sin(t) < -0.3 → 地球儀の裏：非表示）
        = 0.3 + 0.7 × normalize(sin(t))   // 側面〜手前：フェードイン
zIndex  = sin(t)                           // 手前の旗が地球儀の上に重なる

回転速度：
- 1周 = 約50秒（ゆっくり自動回転）
- withAnimation(.linear(duration: 50).repeatForever(autoreverses: false))
```

インタラクション：
- 地球儀の背後（sin(t) < -0.3）の国旗は非表示にし、手前に出てくるとフェードイン
- タップ可能なのは手前の明確に見えている国旗のみ
- スワイプで軌道を任意の方向に回転できる（DragGestureで角度オフセットを加算）
- スワイプ終了後は指の速度に応じた慣性で減速し、停止後2秒で自動回転を再開
- 検索バー入力時は地球儀UIを非表示にし、国旗フィルター一覧を表示

```swift
// 実装イメージ
@State private var rotationAngle: Double = 0       // 自動回転の累積角度
@State private var dragOffset: Double = 0          // スワイプ中のオフセット
@State private var isUserInteracting: Bool = false // 操作中フラグ

// DragGesture
.gesture(DragGesture()
    .onChanged { value in
        isUserInteracting = true
        dragOffset = value.translation.width * 0.5  // 感度調整
    }
    .onEnded { value in
        // 慣性：終了時の速度を角度に加算して減速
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

---

### ② 国情報画面（国旗タップ後）

```
┌─────────────────────────┐
│ ←  オーストラリア 🇦🇺   │
├─────────────────────────┤
│  入国に必要な手続き      │
│ ┌─────────────────────┐ │
│ │ 📄 ETA申請          │ │  ← is_active: true
│ │ 出発7日前までに申請   │ │
│ │ 費用：AUD $20        │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 📄 パスポート残存確認 │ │
│ │ 出発90日前までに確認  │ │
│ └─────────────────────┘ │
│ ┌─────────────────────┐ │
│ │ 📄 持ち込み制限確認  │ │
│ │ 出発14日前までに確認  │ │
│ └─────────────────────┘ │
│                         │
│  ── 現在は不要 ──       │  ← is_active: false の項目
│ ┌─────────────────────┐ │
│ │ 📄 ETIAS（薄く表示） │ │  ← グレーアウト
│ │ 現在は不要です        │ │
│ └─────────────────────┘ │
│                         │
│ ┌─────────────────────┐ │
│ │  この国へ旅行を追加  │ │  ← タップで日程入力シートへ
│ └─────────────────────┘ │
│                         │
│  ※掲載情報は変更される  │
│  場合があります。        │
├─────────────────────────┤
│  🏠    📅    ✅    ⚙️  │
└─────────────────────────┘
```

**日程入力シート（ボトムシート）：**

```
┌─────────────────────────┐
│  旅行日程を入力          │
│                         │
│  出発日  [ 2026/08/15 ] │
│  帰国日  [ 2026/08/25 ] │
│                         │
│  [ 旅行を登録する ]      │  ← タップでTodo自動生成
└─────────────────────────┘
```

**無料ユーザーが2件目を追加しようとしたとき：**
→ 旅行登録ボタンタップ時にプレミアムプロンプト（⑤）を表示する。

---

### ③ カレンダー画面

```
┌─────────────────────────┐
│  ◀  2026年8月  ▶       │
│ 日  月  火  水  木  金  土│
│  2   3   4   5   6  7  8│
│  9  10  11  12  13 14 15│
│ 16  17  18  19  20 21 22│
│ 23  24 [25] 26  27 28 29│  ← ETA期限あり
│ 30  31                  │
├─────────────────────────┤
│  8月25日                │
│ ┌─────────────────────┐ │
│ │ 🇦🇺 ETA申請          │ │
│ │ オーストラリア出発7日前│ │  ← タップで詳細へ
│ └─────────────────────┘ │
├─────────────────────────┤
│  🏠    📅    ✅    ⚙️  │
└─────────────────────────┘
```

カレンダーの日付バッジは `notify_days_before` から自動計算して表示する。

---

### ④ Todo画面

```
┌─────────────────────────┐
│  旅行のTodo             │
│ [🇦🇺 オーストラリア][🇫🇷] │  ← 旅行ごとのタブ（横スクロール）
├─────────────────────────┤
│  出発まで 73 日          │
│                         │
│  📄 書類                │
│  ○  パスポート残存確認  │
│  ✅  ETA申請            │
│  ○  ホテル住所確認      │
│                         │
│  🌏 その他              │
│  ○  持ち込み制限確認    │
│                         │
│  ── 現在は不要 ──       │  ← is_active: false
│  ─  ETIAS（薄く表示）   │     グレーアウト・チェック不可
├─────────────────────────┤
│  🏠    📅    ✅    ⚙️  │
└─────────────────────────┘
```

**通知アイコンをタップした場合（無料ユーザー）：**
→ プレミアムプロンプト（⑤）を表示する。

---

### ⑤ プレミアムプロンプト（ボトムシート）

有料機能（通知・2件目の旅行追加）をタップした際に表示。

```
┌─────────────────────────┐
│                         │
│  ✈️  旅の準備を          │
│      もっとスムーズに    │
│                         │
│  ✅  出発リマインダー通知 │
│  ✅  旅行を無制限に登録  │
│  ✅  過去の旅行を保存    │
│                         │
│  7日間 無料トライアル    │
│  その後 ¥480 / 年       │
│                         │
│ ┌─────────────────────┐ │
│ │  無料で試してみる    │ │  ← 7日間トライアル開始
│ └─────────────────────┘ │
│                         │
│  [ あとで ]             │  ← 閉じる
└─────────────────────────┘
```

---

## 文言設計方針

### 悪い例
```
ESTA Required
```

### 良い例
```
出発前にESTA申請が必要です
出発30日前までに ／ 費用：$21
```

- 英語・専門用語を避け、日本語で完結させる
- 「何を」「いつまでに」「いくらで」を1画面で伝える
- 免責文はすべての国情報画面の末尾に表示する

---

# 16. 情報更新方針

## 基本方針

AI補助による半自動更新。

## 更新フロー

1. 開発者が自身のAIアカウントを使用
2. AIに公式情報確認を依頼（ETA / ESTA / eTA / ビザ / パスポート残存期間 / 入国カード / 税関）
3. AIが更新すべきJSONの差分を出力
4. 開発者が `countries.json` / `templates.json` を編集し `version` と `updated_at` を更新
5. GitHubにPush → ユーザーの次回起動時に自動反映（App Store申請不要）
6. アプリ内バンドルも同じファイルに更新しておく（次回App Storeリリース時に同梱）

## チェックスケジュール

| 頻度 | 確認対象 |
|---|---|
| 月次 | 全テンプレートの`is_active`状態・処理日数・費用 |
| 随時 | 外務省海外安全情報・ニュースで変更を検知した国 |
| 年次 | Country-Template Mappingの全件見直し |

## 制度変更時の対応

- 制度が一時停止・廃止された場合：`is_active` を `false` に変更し `inactive_reason` に理由を記載
- 新制度が開始された場合：`is_active` を `true` に変更
- GitHubにPushすれば即日反映（App Store審査不要）

---

# 17. AI利用方針

## 使う用途
- 情報確認 / 変更検知 / JSON生成 / 更新補助

## 使わない用途
- 入国保証 / 自動判定 / ユーザーごとのリアルタイム検索

---

# 18. 将来的な拡張

- Sherpa API / Timatic 連携
- OCR・パスポート期限検知
- 自動差分検知
- AI通知強化
- Supabase導入（外部API連携・サーバーサイドロジックが必要になった時点で移行を検討）

---

# 19. 免責表示

```text
掲載情報は変更される場合があります。
必ず公式サイトにて最新情報をご確認ください。
```

---

# 20. MVP完成条件

以下をすべて満たした時点でMVP完成とする。

## Phase 1（MVP・リリース対象）

- [ ] 全36カ国・テンプレート登録完了
- [ ] GitHub Raw JSON取得 + SwiftDataキャッシュ完成（オフライン対応含む）
- [ ] Template Engine完成（is_active: falseを除外）
- [ ] Todo自動生成完成（notify_days_before・overdue評価含む）
- [ ] ローカル通知完成（スケジュール通知 + ギリギリ登録時の即時まとめ通知）
- [ ] RevenueCat連携完成（年額¥480・7日間トライアル・同時1件制限）
- [ ] 情報更新フロー確立（GitHub Pushで即時反映）
- [ ] 基本UI完成

## Phase 2（MVP後・優先度高）

- [ ] カスタムTodo追加（プレミアム機能）
- [ ] 過去の旅行履歴（プレミアム機能）

## 通知実装方針

サーバー不要のローカル通知（UNUserNotificationCenter）を使用する。
出発日から逆算したタイマーで端末内にスケジュールするため、APNsは使用しない。
