// Views_PassportView.swift
// travel.com

import SwiftUI

struct PassportView: View {

    let isPremium: Bool

    @State private var manager = PassportManager()
    @State private var editingDate: Date = Date()
    @State private var isEditing = false
    @State private var showPaywall = false

    var body: some View {
        List {
            if !isPremium {
                lockedSection
            } else if manager.expiryDate == nil || isEditing {
                datePickerSection
            } else {
                countdownSection
                actionsSection
            }
        }
        .navigationTitle("パスポート管理")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) {
            PremiumPaywallSheet()
        }
    }

    // MARK: - Locked

    private var lockedSection: some View {
        Section {
            VStack(spacing: 20) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(.secondary)

                VStack(spacing: 6) {
                    Text("プレミアムプランの機能")
                        .font(.headline)
                    Text("パスポートの有効期限を登録すると、更新時期を自動でお知らせします。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                Button {
                    showPaywall = true
                } label: {
                    Text("アップグレードする")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                        .cornerRadius(12)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
        }
    }

    // MARK: - DatePicker

    private var datePickerSection: some View {
        Section {
            if manager.expiryDate == nil {
                VStack(spacing: 8) {
                    Image(systemName: "doc.badge.clock")
                        .font(.system(size: 36))
                        .foregroundStyle(Color.accentColor)
                    Text("有効期限を登録してください")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 16)
            }

            DatePicker("有効期限", selection: $editingDate, in: Date()..., displayedComponents: .date)
                .datePickerStyle(.compact)

            Button {
                manager.expiryDate = editingDate
                isEditing = false
            } label: {
                Text(isEditing ? "保存する" : "登録する")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .tint(.accentColor)

            if isEditing {
                Button("キャンセル", role: .cancel) {
                    isEditing = false
                }
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            editingDate = manager.expiryDate ?? Date()
        }
    }

    // MARK: - Countdown

    private var countdownSection: some View {
        Section {
            VStack(spacing: 10) {
                if let days = manager.daysUntilExpiry {
                    if days < 0 {
                        Label("有効期限が切れています", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .foregroundStyle(.red)
                    } else {
                        Text("有効期限まで")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                        HStack(alignment: .lastTextBaseline, spacing: 4) {
                            Text("\(days)")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundStyle(statusColor(days: days))
                            Text("日")
                                .font(.title)
                                .bold()
                                .foregroundStyle(statusColor(days: days))
                        }

                        if let date = manager.expiryDate {
                            Text(date, style: .date)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if days <= 180 {
                            Label(
                                days <= 90 ? "早めに更新してください" : "更新時期が近づいています",
                                systemImage: "exclamationmark.triangle.fill"
                            )
                            .font(.caption)
                            .bold()
                            .foregroundStyle(days <= 90 ? Color.red : Color.orange)
                            .padding(.top, 4)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
    }

    // MARK: - Actions

    private var actionsSection: some View {
        Section {
            Button {
                editingDate = manager.expiryDate ?? Date()
                isEditing = true
            } label: {
                Label("有効期限を変更する", systemImage: "pencil")
            }

            Button(role: .destructive) {
                manager.clear()
            } label: {
                Label("登録を削除する", systemImage: "trash")
            }
        }
    }

    // MARK: - Helpers

    private func statusColor(days: Int) -> Color {
        if days <= 90 { return .red }
        if days <= 180 { return .orange }
        return .primary
    }
}

#Preview {
    NavigationStack {
        PassportView(isPremium: true)
    }
}
