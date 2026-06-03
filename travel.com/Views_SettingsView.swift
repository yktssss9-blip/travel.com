// Views_SettingsView.swift
// travel.com

import SwiftUI
import StoreKit

struct SettingsView: View {

    @EnvironmentObject private var subscriptionService: SubscriptionService
    @Environment(\.requestReview) private var requestReview
    @AppStorage("appearance_mode") private var appearanceMode: AppearanceMode = .dark
    @State private var notificationsEnabled = true
    @State private var showPaywall = false
    @State private var passportManager = PassportManager()
    @State private var isEditingPassport = false
    @State private var passportEditingDate: Date = Date()

    private let appVersion: String = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    private let buildNumber: String = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

    var body: some View {
        NavigationStack {
            List {

                // サブスク状態カード
                Section {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(subscriptionService.isPremium ? Color.yellow.opacity(0.2) : Color(.systemGray5))
                                .frame(width: 48, height: 48)
                            Image(systemName: subscriptionService.isPremium ? "star.fill" : "star")
                                .font(.title3)
                                .foregroundStyle(subscriptionService.isPremium ? Color.yellow : Color.secondary)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(subscriptionService.isPremium ? "プレミアムプラン" : "無料プラン")
                                .font(.headline)
                            Text(subscriptionService.isPremium ? "すべての機能をご利用いただけます" : "旅行の登録は1件まで")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        if !subscriptionService.isPremium {
                            Button("アップグレード") {
                                showPaywall = true
                            }
                            .font(.caption)
                            .bold()
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // 外観設定
                Section("外観") {
                    Picker("カラーモード", selection: $appearanceMode) {
                        ForEach(AppearanceMode.allCases, id: \.self) { mode in
                            Text(mode.displayName).tag(mode)
                        }
                    }
                }

                // パスポート管理
                Section("パスポート管理") {
                    if !subscriptionService.isPremium {
                        HStack(spacing: 12) {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("プレミアムプランの機能")
                                    .font(.subheadline)
                                Text("有効期限をカウントダウンでお知らせします")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("アップグレード") {
                                showPaywall = true
                            }
                            .font(.caption)
                            .bold()
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .cornerRadius(8)
                        }
                    } else if passportManager.expiryDate == nil || isEditingPassport {
                        if passportManager.expiryDate == nil {
                            Label("有効期限を登録してください", systemImage: "doc.badge.clock")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        DatePicker(
                            "有効期限",
                            selection: $passportEditingDate,
                            in: Date()...,
                            displayedComponents: .date
                        )
                        Button {
                            passportManager.expiryDate = passportEditingDate
                            isEditingPassport = false
                        } label: {
                            Text(isEditingPassport ? "保存する" : "登録する")
                                .frame(maxWidth: .infinity)
                        }
                        .tint(.accentColor)
                        if isEditingPassport {
                            Button("キャンセル", role: .cancel) {
                                isEditingPassport = false
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        if let days = passportManager.daysUntilExpiry {
                            HStack(spacing: 14) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(passportStatusColor(days: days).opacity(0.18))
                                        .frame(width: 52, height: 52)
                                    Image(systemName: "doc.text.fill")
                                        .font(.title2)
                                        .foregroundStyle(passportStatusColor(days: days))
                                }
                                VStack(alignment: .leading, spacing: 3) {
                                    Text("パスポート有効期限")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    if let date = passportManager.expiryDate {
                                        Text(date, style: .date)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 0) {
                                    if days < 0 {
                                        Text("期限切れ")
                                            .font(.system(.headline, design: .rounded, weight: .black))
                                            .foregroundStyle(.red)
                                    } else {
                                        Text("\(days)")
                                            .font(.system(size: 30, weight: .black, design: .rounded))
                                            .foregroundStyle(passportStatusColor(days: days))
                                        Text("日後")
                                            .font(.caption2)
                                            .fontWeight(.bold)
                                            .foregroundStyle(passportStatusColor(days: days).opacity(0.75))
                                    }
                                }
                            }
                            if days <= 180 {
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.caption)
                                    Text(days < 0 ? "有効期限が切れています" : days <= 90 ? "早めに更新してください" : "更新時期が近づいています")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(days <= 90 ? Color.red : Color.orange)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background((days <= 90 ? Color.red : Color.orange).opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                        Button {
                            passportEditingDate = passportManager.expiryDate ?? Date()
                            isEditingPassport = true
                        } label: {
                            Label("有効期限を変更する", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            passportManager.clear()
                        } label: {
                            Label("登録を削除する", systemImage: "trash")
                        }
                    }
                }

                // 通知設定
                Section("通知設定") {
                    Toggle(isOn: $notificationsEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("準備リマインダー")
                                Text("出発前の大切な手続きをお知らせします")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "bell.badge.fill")
                                .foregroundStyle(.orange)
                        }
                    }
                    .disabled(!subscriptionService.isPremium)
                    .opacity(subscriptionService.isPremium ? 1.0 : 0.5)

                    if !subscriptionService.isPremium {
                        Label("通知機能はプレミアムプランでご利用いただけます", systemImage: "lock.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // 購入管理
                Section("購入管理") {
                    Button {
                        // TODO: RevenueCat restorePurchases に差し替える
                    } label: {
                        Label("購入を復元する", systemImage: "arrow.clockwise")
                    }
                }

                // サポート
                Section("サポート") {
                    Button {
                        requestReview()
                    } label: {
                        Label("App Storeでレビューを書く", systemImage: "star.bubble")
                    }

                    Button {
                        if let url = URL(string: "mailto:sykt.feedback@gmail.com") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("フィードバックを送る", systemImage: "envelope")
                    }
                }

                // アプリ情報
                Section("アプリ情報") {
                    LabeledContent("バージョン", value: "\(appVersion) (\(buildNumber))")

                    Link(destination: URL(string: "https://example.com/terms")!) {
                        Label("利用規約", systemImage: "doc.text")
                    }

                    Link(destination: URL(string: "https://example.com/privacy")!) {
                        Label("プライバシーポリシー", systemImage: "hand.raised")
                    }
                }

                // 免責
                Section {
                    Text("掲載している渡航要件・ビザ情報は管理者ができる限り最新の状態に保つよう努めていますが、各国政府・大使館の公式情報ではありません。最新情報は必ず各国大使館または公式機関のウェブサイトにてご確認ください。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showPaywall) {
                PremiumPaywallSheet()
            }
        }
    }
    private func passportStatusColor(days: Int) -> Color {
        if days < 0 { return .red }
        if days <= 90 { return .red }
        if days <= 180 { return .orange }
        return .secondary
    }
}

#Preview {
    SettingsView()
        .environmentObject(SubscriptionService.shared)
}
