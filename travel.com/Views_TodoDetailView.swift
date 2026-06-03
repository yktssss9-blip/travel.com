// Views_TodoDetailView.swift
// travel.com

import SwiftUI

struct TodoDetailView: View {
    let item: TemplateItem
    let isCompleted: Bool
    let onToggleComplete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var passportManager = PassportManager()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // カテゴリバッジ
                Label(item.category.displayName, systemImage: item.category.systemImageName)
                    .font(.subheadline)
                    .bold()
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.systemGray5))
                    .cornerRadius(8)

                // 説明文
                Text(item.description)
                    .font(.body)
                    .foregroundStyle(.primary)

                // パスポート情報セクション
                if item.id.contains("passport") {
                    passportInfoSection
                }

                // 必要なものセクション
                if let docs = item.requiredDocuments, !docs.isEmpty {
                    SectionCard(title: "必要なもの") {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(docs, id: \.self) { doc in
                                Label(doc, systemImage: "checkmark")
                                    .font(.subheadline)
                            }
                        }
                    }
                }

                // 詳細情報セクション
                let hasDetail = item.costUSD != nil
                    || item.processingDaysMax != nil
                    || item.validityMonths != nil
                    || item.notifyDaysBefore != nil
                if hasDetail {
                    SectionCard(title: "詳細情報") {
                        VStack(spacing: 0) {
                            if let cost = item.costUSD {
                                DetailRow(label: "費用", value: String(format: "$%.0f", cost))
                            }
                            if let days = item.processingDaysMax {
                                DetailRow(label: "処理時間", value: "最大\(days)日")
                            }
                            if let months = item.validityMonths {
                                let validityText = months >= 12
                                    ? "\(months / 12)年間"
                                    : "\(months)ヶ月"
                                DetailRow(label: "有効期限", value: validityText)
                            }
                            if let notify = item.notifyDaysBefore {
                                DetailRow(label: "通知", value: "出発\(notify)日前")
                            }
                        }
                    }
                }

                // 公式サイトボタン
                if let url = item.officialURL {
                    Button {
                        openURL(url)
                    } label: {
                        HStack {
                            Image(systemName: "globe")
                            Text("公式サイトで申請する")
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                    }
                }

                // 完了トグルボタン
                Button(action: onToggleComplete) {
                    HStack {
                        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(isCompleted ? .green : .secondary)
                        Text(isCompleted ? "完了済み" : "完了としてマーク")
                            .bold()
                            .foregroundStyle(isCompleted ? .green : .primary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
        }
    }

    @ViewBuilder
    private var passportInfoSection: some View {
        if let days = passportManager.daysUntilExpiry,
           let expiryDate = passportManager.expiryDate {
            SectionCard(title: "登録済みパスポート") {
                VStack(spacing: 0) {
                    HStack {
                        Text("有効期限")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(expiryDate, style: .date)
                            .font(.subheadline)
                            .bold()
                    }
                    .padding(.vertical, 8)
                    Divider()
                    HStack {
                        Text("残存期間")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(days < 0 ? "期限切れ" : "\(days)日")
                            .font(.subheadline)
                            .bold()
                            .foregroundStyle(passportDaysColor(days: days))
                    }
                    .padding(.vertical, 8)
                    if days < 0 || days <= 180 {
                        Divider()
                        Label(
                            days < 0
                                ? "有効期限が切れています"
                                : days <= 90 ? "早めに更新してください" : "更新時期が近づいています",
                            systemImage: "exclamationmark.triangle.fill"
                        )
                        .font(.caption)
                        .bold()
                        .foregroundStyle(days < 0 || days <= 90 ? Color.red : Color.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 8)
                    }
                }
            }
        }
    }

    private func passportDaysColor(days: Int) -> Color {
        if days < 0 { return .red }
        if days <= 90 { return .red }
        if days <= 180 { return .orange }
        return .green
    }
}

// MARK: - SectionCard

private struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline)
                .bold()
                .foregroundStyle(.secondary)
            content()
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - DetailRow

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .bold()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        TodoDetailView(
            item: TemplateItem(
                id: "esta-001",
                title: "ESTA申請",
                description: "出発前にESTA申請が必要です。渡航72時間前までに申請を完了してください。",
                category: .documents,
                officialURL: URL(string: "https://esta.cbp.dhs.gov"),
                costUSD: 21,
                processingDaysMax: 3,
                validityMonths: 24,
                notifyDaysBefore: 30,
                isActive: true,
                inactiveReason: nil
            ),
            isCompleted: false,
            onToggleComplete: {}
        )
    }
}
