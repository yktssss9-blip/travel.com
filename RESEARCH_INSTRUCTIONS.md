# データリサーチ指示書

## アプリ概要

日本人旅行者向けの海外旅行準備アプリ。ユーザーが渡航先の国を選ぶと、その国に必要な準備Todoリストが自動生成される。

データは2つのJSONファイルで管理している：
- `countries.json` ── 国の一覧と、どのテンプレートを使うか
- `templates.json` ── 国ごとの準備チェックリスト

---

## JSONスキーマ（出力時の形式）

### countries.json

```json
{
  "version": "2026.06",
  "updated_at": "YYYY-MM-DD",
  "countries": [
    {
      "country_code": "Vietnam",
      "country_name_ja": "ベトナム",
      "template_id": "vietnam"
    }
  ]
}
```

### templates.json

```json
{
  "version": "2026.06",
  "updated_at": "YYYY-MM-DD",
  "templates": [
    {
      "template_id": "vietnam",
      "title": "ベトナム eVisa",
      "required_items": [
        {
          "id": "vietnam_evisa",
          "title": "eVisa申請",
          "description": "【内容・手順・注意点を200字以内で】",
          "category": "documents",
          "official_url": "https://...",
          "cost_usd": 25,
          "processing_days_max": 3,
          "validity_months": 3,
          "notify_days_before": 14,
          "is_active": true,
          "inactive_reason": null,
          "required_documents": ["有効なパスポート（残存6ヶ月以上）", "証明写真（デジタル）", "クレジットカード"]
        }
      ]
    }
  ]
}
```

### カテゴリの種類

| category | 意味 |
|---|---|
| `documents` | ビザ・パスポート・入国カードなど書類 |
| `money` | 外貨両替・クレジットカード・保険費用など |
| `health` | 海外旅行保険・ワクチン・薬など |
| `luggage` | 荷物・変換プラグ・SIMなど |
| `other` | その他（持ち込み制限など） |

### フィールドの詳細

| フィールド | 型 | 説明 |
|---|---|---|
| `id` | string | テンプレート内でユニークなID（英小文字・アンダースコア） |
| `cost_usd` | number \| null | 費用（USD換算。無料ならnull） |
| `processing_days_max` | number \| null | 審査に最大何日かかるか |
| `validity_months` | number \| null | 有効期限（ヶ月） |
| `notify_days_before` | number \| null | 出発何日前に通知するか |
| `is_active` | boolean | 2026年6月時点で日本人に必要かどうか |
| `inactive_reason` | string \| null | is_active=falseの理由（免除中など） |

---

## リサーチ対象

### 1. テンプレートを国ごとに分割する

現在「asean_simple」「evisa」で複数国をまとめているが、国ごとに必要な手続きが違うため分割する。

以下の国について**個別テンプレートを作成**してください：

| 国 | 現在のtemplate_id | 課題 |
|---|---|---|
| ベトナム | evisa | eVisaの公式URL・費用・処理日数を正確に |
| インドネシア | evisa | Visa on Arrival と eVisa の両方を記載 |
| インド | evisa | e-Tourist Visa の詳細 |
| エジプト | evisa | Visa on Arrival と eVisa の両方を記載 |
| カンボジア | evisa | eVisaとVoAの両方を記載 |
| スリランカ | evisa | ETA（電子渡航認証）の詳細 |
| UAE | asean_simple | 日本人はVISA不要（30日）だが入国条件あり |
| トルコ | asean_simple | 日本人はVISA不要（90日）だが注意点あり |
| モルディブ | asean_simple | 日本人はVISA不要・観光税（$6）あり |
| メキシコ | asean_simple | 日本人はVISA不要（180日） |
| タイ | asean_simple | ビザなし（30→60日への変更状況確認） |
| シンガポール | asean_simple | ビザなし・ICA入国カード確認 |
| フィリピン | asean_simple | ビザなし（30日）・入国カードあり |
| マレーシア | asean_simple | ビザなし（30日）・入国カードあり |
| 台湾 | asean_simple | ビザなし（90日）・注意点 |
| 香港 | asean_simple | ビザなし（90日）・注意点 |

---

### 2. 各テンプレートに不足しているカテゴリを追加

現在 `documents` のみで `money`・`health`・`luggage` が空。
以下の項目を**全テンプレート共通**または**国別**で追加してください。

#### money カテゴリ（追加すべき項目の例）

- 外貨両替・現地通貨の準備
  - その国で現金が必要かどうか
  - 空港ATMかレートが良いのはどちらか
- クレジットカードの海外設定
  - その国でクレカは使えるか
  - 不正利用防止設定の解除が必要か
- 海外旅行保険
  - クレカ付帯の確認
  - 現地での医療費水準

#### health カテゴリ（追加すべき項目の例）

- 海外旅行保険の加入
  - 保険証のコピーを持参
- ワクチン・予防接種
  - 国ごとに推奨・必須ワクチンが違う
  - （例）東南アジア：A型肝炎・破傷風推奨
  - （例）インド：腸チフス推奨
- 常備薬の準備
  - 胃腸薬・解熱剤・絆創膏など
- 水道水の安全性
  - ミネラルウォーター必須かどうか

#### luggage カテゴリ（追加すべき項目の例）

- 電源変換プラグ
  - その国のコンセントの形状（AタイプはOK/BFタイプは要変換など）
- eSIM・海外SIM
  - その国で使えるeSIMの事前購入を推奨するか
- 荷物の重量制限確認
  - 航空会社の手荷物規定

---

### 3. 既存テンプレートの精度向上

以下の項目を2026年6月時点の最新情報で確認・修正してください：

| テンプレート | 確認事項 |
|---|---|
| schengen | ETIASの開始時期（2026年時点の状況）、シェンゲン90/180ルールの確認ツールURL |
| esta | ESTA費用（現在$21か確認）、公式URL |
| canada_eta | eTA費用（CAD $7か確認）、公式URL |
| uk_eta | UK ETA費用（£20か確認）、日本人向けの開始日、公式URL |
| australia_eta | ETAの公式アプリ名・費用（AUD $20か確認）、公式URL |
| nzeta | NZeTA費用・IVL観光税額（NZD$100か確認）、公式URL |
| korea | K-ETA免除の現在の状況（2026年6月時点） |
| china | ビザ免除措置の延長状況（2026年12月末以降も継続か） |

---

## 出力形式

以下の形式で出力してください：

1. **countries.json の完全な修正版**
   - 国コード（country_code）はそのまま（英語の国名）
   - 各国が正しい template_id を参照するよう更新

2. **templates.json の完全な修正版**
   - 全テンプレートを含む
   - 各テンプレートに documents・money・health・luggage カテゴリの項目を含める
   - 国ごとに異なる内容は別テンプレートに分割

---

## 情報源の優先順位

1. **公式サイト**（各国の入国管理局・大使館・ビザ申請サービス）
2. **外務省の海外安全情報**（https://www.anzen.mofa.go.jp）
3. **厚生労働省の感染症情報**（ワクチン情報）
4. **各航空会社の案内**（手荷物規定）

情報の鮮度が重要なため、**2026年時点の最新情報**で記載してください。  
不確かな情報には `"inactive_reason"` に「要確認」と記載し、`is_active: false` にしてください。

---

## 免責事項の扱い

各 `description` の末尾に必要に応じて「最新情報は公式サイトをご確認ください」を追記してください。  
アプリ内でも免責文を表示しているため、過度な免責記述は不要です。
