// Views_PremiumPaywallSheet.swift
// travel.com

import SwiftUI

struct PremiumPaywallSheet: View {

    @Environment(\.dismiss) private var dismiss

    private let benefits: [(icon: String, title: String, description: String)] = [
        ("bell.badge.fill",   "出発前通知",     "大切な手続きを忘れないようにリマインドします"),
        ("infinity",          "旅行無制限登録",  "何件でも旅行を登録できます"),
        ("clock.arrow.circlepath", "旅行履歴管理", "過去の旅行記録をいつでも確認できます"),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {

                // ヘッダー
                VStack(spacing: 12) {
                    Text("✈️")
                        .font(.system(size: 60))

                    Text("旅の準備をもっとスムーズに")
                        .font(.title2)
                        .bold()
                        .multilineTextAlignment(.center)

                    Text("プレミアムプランで、準備の抜け漏れをゼロに。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 16)

                // 特典リスト
                VStack(spacing: 0) {
                    ForEach(Array(benefits.enumerated()), id: \.offset) { _, benefit in
                        HStack(spacing: 14) {
                            Image(systemName: benefit.icon)
                                .font(.title3)
                                .foregroundStyle(Color.accentColor)
                                .frame(width: 32)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(benefit.title)
                                    .font(.subheadline)
                                    .bold()
                                Text(benefit.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                        }
                        .padding(.vertical, 14)
                        .padding(.horizontal)

                        Divider()
                            .padding(.leading, 60)
                    }
                }
                .background(Color(.systemGray6))
                .cornerRadius(14)
                .padding(.horizontal)

                Spacer()

                // CTA
                VStack(spacing: 12) {
                    Button {
                        // TODO: RevenueCat連携に差し替える
                        dismiss()
                    } label: {
                        Text("7日間無料で試す")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .cornerRadius(14)
                    }
                    .padding(.horizontal)

                    Button("あとで") {
                        dismiss()
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    Text("7日間の無料トライアル終了後、自動的に有料プランに移行します。いつでもキャンセル可能です。")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.bottom, 32)
            }
            .navigationTitle("プレミアムプラン")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    PremiumPaywallSheet()
}
