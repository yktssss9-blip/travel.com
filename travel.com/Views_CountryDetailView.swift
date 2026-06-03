// Views_CountryDetailView.swift
// travel.com

import SwiftUI

struct CountryDetailView: View {

    let country: OrbitCountry
    let existingTripCount: Int
    var trip: Trip? = nil

    @State private var showAddTrip = false
    @State private var activeItems: [TemplateItem] = []
    @State private var inactiveItems: [TemplateItem] = []
    @State private var travelTips: [TravelTip] = []
    @State private var officialEntryURL: URL? = nil
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var navigationState: NavigationState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // 国旗・国名ヘッダー
                    HStack(spacing: 16) {
                        Text(country.flag)
                            .font(.system(size: 64))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(country.nameJa)
                                .font(.largeTitle)
                                .bold()
                            Text(country.id)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(16)

                    // 公式入国情報リンク
                    if let url = officialEntryURL {
                        Link(destination: url) {
                            HStack(spacing: 10) {
                                Image(systemName: "globe")
                                    .font(.body)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("入国・ビザの公式情報を確認")
                                        .font(.subheadline)
                                        .bold()
                                    Text(url.host ?? "")
                                        .font(.caption2)
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                            }
                            .padding(14)
                            .background(Color.accentColor)
                            .foregroundStyle(.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }

                    // isActive: true のTemplateItem一覧
                    if !activeItems.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("準備リスト")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(activeItems) { item in
                                TemplateItemCard(item: item)
                                    .padding(.horizontal)
                            }
                        }
                    } else {
                        VStack(spacing: 8) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundStyle(.secondary)
                            Text("準備リストを読み込み中...")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                    }

                    // isActive: false セクション
                    if !inactiveItems.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("現在は不要")
                                    .font(.headline)
                                    .foregroundStyle(.secondary)
                                Text("(\(inactiveItems.count)件)")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal)

                            ForEach(inactiveItems) { item in
                                TemplateItemCard(item: item, isInactive: true)
                                    .padding(.horizontal)
                            }
                        }
                    }

                    // 渡航情報
                    if !travelTips.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("渡航情報")
                                .font(.headline)
                                .padding(.horizontal)

                            ForEach(travelTips) { tip in
                                TravelTipCard(tip: tip)
                                    .padding(.horizontal)
                            }
                        }
                    }

                    // 旅行追加ボタン / Todoリストへ
                    if let trip {
                        Button {
                            navigationState.selectedTripId = trip.id
                            navigationState.selectedTab = 2
                            dismiss()
                        } label: {
                            Label("Todoリストへ", systemImage: "checkmark.circle.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentColor)
                                .foregroundStyle(.white)
                                .cornerRadius(14)
                        }
                        .padding(.horizontal)
                    } else {
                        Button {
                            showAddTrip = true
                        } label: {
                            Label("この国へ旅行を追加", systemImage: "plus.circle.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.accentColor)
                                .foregroundStyle(.white)
                                .cornerRadius(14)
                        }
                        .padding(.horizontal)
                    }

                    // 免責テキスト
                    Text("掲載情報は変更される場合があります。必ず公式サイトにてご確認ください。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                        .padding(.bottom)
                }
                .padding(.vertical)
            }
            .navigationTitle(country.nameJa)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("閉じる") { dismiss() }
                }
            }
            .sheet(isPresented: $showAddTrip) {
                AddTripSheet(country: country, existingTripCount: existingTripCount)
            }
            .task {
                loadTemplate()
            }
        }
    }

    // MARK: - Template Loading

    private func loadTemplate() {
        guard let templateId = resolveTemplateId() else { return }

        guard let response = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: "templates"),
              let template = response.templates.first(where: { $0.templateId == templateId })
        else { return }

        let items = template.requiredItems.map { $0.toTemplateItem() }
        activeItems = items.filter { $0.isActive }
        inactiveItems = items.filter { !$0.isActive }
        travelTips = template.travelTips.map { $0.toTravelTip() }
        officialEntryURL = activeItems.first(where: { $0.officialURL != nil })?.officialURL
    }

    private func resolveTemplateId() -> String? {
        // シェンゲン圏の個別国は schengen テンプレートを使用
        if Self.schengenCountryNames.contains(country.nameJa) {
            return "schengen"
        }

        guard let response = try? JSONLoader.loadBundle(CountriesResponse.self, fileName: "countries") else { return nil }
        return response.countries.first(where: { $0.countryNameJa == country.nameJa })?.templateId
    }

    private static let schengenCountryNames: Set<String> = [
        "フランス", "イタリア", "スペイン", "ドイツ", "オランダ",
        "ベルギー", "オーストリア", "ポルトガル", "ギリシャ", "チェコ", "スイス",
    ]
}

// MARK: - TemplateItemCard

private struct TemplateItemCard: View {

    let item: TemplateItem
    var isInactive: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: item.category.systemImageName)
                    .foregroundStyle(isInactive ? Color.secondary : Color.accentColor)
                    .frame(width: 20)

                Text(item.title)
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(isInactive ? .secondary : .primary)

                Spacer()

                Text(item.category.displayName)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(isInactive ? Color(.systemGray5) : Color.accentColor.opacity(0.12))
                    .foregroundStyle(isInactive ? Color.secondary : Color.accentColor)
                    .cornerRadius(6)
            }

            Text(item.description)
                .font(.caption)
                .foregroundStyle(.secondary)

            if let days = item.notifyDaysBefore {
                Text("出発\(days)日前までに確認")
                    .font(.caption2)
                    .foregroundStyle(isInactive ? Color.secondary : Color.orange)
            }

            if let cost = item.costUSD {
                Text("費用目安：$\(Int(cost))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if isInactive, let reason = item.inactiveReason {
                Text(reason)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .italic()
            }
        }
        .padding(14)
        .background(isInactive ? Color(.systemGray6) : Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isInactive ? Color.clear : Color(.systemGray5), lineWidth: 1)
        )
        .opacity(isInactive ? 0.7 : 1.0)
    }
}

// MARK: - TravelTipCard

private struct TravelTipCard: View {

    let tip: TravelTip

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: tip.category.systemImageName)
                    .font(.title3)
                    .foregroundStyle(categoryColor)
                    .frame(width: 28)

                VStack(alignment: .leading, spacing: 4) {
                    Text(tip.title)
                        .font(.subheadline)
                        .bold()
                    Text(tip.body)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(14)

            if let url = tip.officialURL {
                Divider()
                    .padding(.horizontal, 14)

                Link(destination: url) {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption2)
                        Text("公式サイトで確認")
                            .font(.caption)
                            .bold()
                    }
                    .foregroundStyle(Color.accentColor)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(.systemGray5), lineWidth: 1)
        )
    }

    private var categoryColor: Color {
        switch tip.category {
        case .money:   return .green
        case .health:  return .red
        case .luggage: return .blue
        case .other:   return .secondary
        }
    }
}

#Preview {
    CountryDetailView(
        country: OrbitCountry(id: "VN", flag: "🇻🇳", nameJa: "ベトナム"),
        existingTripCount: 0
    )
    .environmentObject(NavigationState())
}
