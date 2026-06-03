// Views_HomeView.swift
// travel.com

import SwiftData
import SwiftUI

struct HomeView: View {

    @EnvironmentObject var tripStore: TripStore

    @State private var searchText = ""
    @State private var selectedCountry: OrbitCountry? = nil
    @State private var selectedTripForDetail: Trip? = nil

    private var filteredCountries: [OrbitCountry] {
        guard !searchText.isEmpty else { return [] }
        return CountryOrbitView.countries.filter {
            $0.nameJa.localizedCaseInsensitiveContains(searchText) ||
            $0.id.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {

                    SearchBar(text: $searchText)
                        .padding(.horizontal)

                    if !searchText.isEmpty {
                        CountrySearchResultsView(
                            countries: filteredCountries,
                            onSelect: { selectedCountry = $0 }
                        )
                        .padding(.horizontal)
                    } else {

                        // ダークサマリーカード
                        DarkSummaryBanner(trips: tripStore.trips)
                            .padding(.horizontal)

                        // 国旗オービット
                        CountryOrbitView { country in
                            selectedCountry = country
                        }

                        // 旅行リスト
                        if tripStore.trips.isEmpty {
                            EmptyStateView()
                                .padding(.top, 8)
                        } else {
                            TripListSection(
                                trips: tripStore.trips,
                                onDelete: { trip in tripStore.deleteTrip(trip) },
                                onTripTap: { trip in selectedTripForDetail = trip }
                            )
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 24)
            }
            .navigationTitle("トラベル")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $selectedCountry) { country in
                CountryDetailView(country: country, existingTripCount: tripStore.trips.count)
            }
            .sheet(item: $selectedTripForDetail) { trip in
                let orbitCountry = CountryOrbitView.countries.first(where: { $0.id == trip.countryCode })
                    ?? OrbitCountry(id: trip.countryCode, flag: "🏳️", nameJa: trip.countryCode)
                CountryDetailView(country: orbitCountry, existingTripCount: tripStore.trips.count, trip: trip)
            }
        }
    }
}

// MARK: - DarkSummaryBanner

private struct DarkSummaryBanner: View {

    let trips: [Trip]

    private static let flagByCode = Dictionary(
        uniqueKeysWithValues: CountryOrbitView.countries.map { ($0.id, $0.flag) }
    )
    private static let nameByCode = Dictionary(
        uniqueKeysWithValues: CountryOrbitView.countries.map { ($0.id, $0.nameJa) }
    )

    private var nextTrip: Trip? {
        trips.filter { $0.daysUntilDeparture > 0 }
            .sorted { $0.daysUntilDeparture < $1.daysUntilDeparture }
            .first
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(nextTrip != nil ? "次の旅行まで" : trips.isEmpty ? "旅行を登録しよう" : "登録中の旅行")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                        .textCase(.none)

                    if let trip = nextTrip {
                        HStack(alignment: .lastTextBaseline, spacing: 4) {
                            Text("\(trip.daysUntilDeparture)")
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("日")
                                .font(.title2)
                                .bold()
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    } else if trips.isEmpty {
                        Text("国旗をタップ")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    } else {
                        HStack(alignment: .lastTextBaseline, spacing: 4) {
                            Text("\(trips.count)")
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                            Text("件")
                                .font(.title2)
                                .bold()
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                }
                Spacer()
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("登録中")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.5))
                    Text("\(trips.count)件")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.white)
                }

                Spacer()

                if let trip = nextTrip,
                   let flag = Self.flagByCode[trip.countryCode],
                   let name = Self.nameByCode[trip.countryCode] {
                    HStack(spacing: 6) {
                        Text(flag)
                            .font(.title3)
                        Text(name)
                            .font(.subheadline)
                            .bold()
                            .foregroundStyle(.white)
                    }
                }
            }
        }
        .padding(22)
        .background(
            ZStack {
                Color.black
                // 背景の装飾円（参考UIのグラデーション風）
                Circle()
                    .fill(Color.white.opacity(0.04))
                    .frame(width: 200, height: 200)
                    .offset(x: 80, y: -20)
                Circle()
                    .fill(Color.white.opacity(0.03))
                    .frame(width: 140, height: 140)
                    .offset(x: 100, y: 40)
            }
        )
        .cornerRadius(20)
    }
}

// MARK: - SearchBar

struct SearchBar: View {

    @Binding var text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("国名・旅行を検索", text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - CountrySearchResultsView

struct CountrySearchResultsView: View {

    let countries: [OrbitCountry]
    let onSelect: (OrbitCountry) -> Void

    var body: some View {
        if countries.isEmpty {
            Text("該当する国が見つかりません")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 40)
        } else {
            VStack(spacing: 0) {
                ForEach(Array(countries.enumerated()), id: \.element.id) { i, country in
                    Button {
                        onSelect(country)
                    } label: {
                        HStack(spacing: 14) {
                            Text(country.flag)
                                .font(.system(size: 30))
                                .frame(width: 46, height: 46)
                                .background(Color(.systemGray6))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            Text(country.nameJa)
                                .font(.body)
                                .bold()
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal)
                    }
                    if i < countries.count - 1 {
                        Divider().padding(.leading, 76)
                    }
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        }
    }
}

// MARK: - TripListSection

struct TripListSection: View {

    let trips: [Trip]
    let onDelete: (Trip) -> Void
    var onTripTap: ((Trip) -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("登録中の旅行")
                .font(.subheadline)
                .bold()
                .foregroundStyle(.secondary)

            VStack(spacing: 0) {
                ForEach(Array(trips.enumerated()), id: \.element.id) { i, trip in
                    TripCard(
                        trip: trip,
                        onDelete: onDelete,
                        onTap: { onTripTap?(trip) }
                    )
                    if i < trips.count - 1 {
                        Divider().padding(.leading, 88)
                    }
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
        }
    }
}

// MARK: - TripCard

struct TripCard: View {

    let trip: Trip
    var onDelete: ((Trip) -> Void)? = nil
    var onTap: (() -> Void)? = nil

    @State private var isEditing = false
    @State private var showDeleteAlert = false

    private static let flagByCode: [String: String] = [
        "FR": "🇫🇷", "IT": "🇮🇹", "ES": "🇪🇸", "DE": "🇩🇪", "NL": "🇳🇱",
        "BE": "🇧🇪", "AT": "🇦🇹", "PT": "🇵🇹", "GR": "🇬🇷", "CZ": "🇨🇿",
        "CH": "🇨🇭", "US": "🇺🇸", "GU": "🇬🇺", "HI": "🇺🇸", "CA": "🇨🇦",
        "GB": "🇬🇧", "AU": "🇦🇺", "NZ": "🇳🇿", "KR": "🇰🇷", "TW": "🇹🇼",
        "HK": "🇭🇰", "TH": "🇹🇭", "SG": "🇸🇬", "PH": "🇵🇭", "MY": "🇲🇾",
        "AE": "🇦🇪", "TR": "🇹🇷", "MV": "🇲🇻", "MX": "🇲🇽", "VN": "🇻🇳",
        "ID": "🇮🇩", "EG": "🇪🇬", "KH": "🇰🇭", "LK": "🇱🇰", "IN": "🇮🇳",
        "CN": "🇨🇳",
    ]

    private static let nameByCode: [String: String] = [
        "FR": "フランス", "IT": "イタリア", "ES": "スペイン", "DE": "ドイツ",
        "NL": "オランダ", "BE": "ベルギー", "AT": "オーストリア", "PT": "ポルトガル",
        "GR": "ギリシャ", "CZ": "チェコ", "CH": "スイス", "US": "アメリカ",
        "GU": "グアム", "HI": "ハワイ", "CA": "カナダ", "GB": "イギリス",
        "AU": "オーストラリア", "NZ": "ニュージーランド", "KR": "韓国", "TW": "台湾",
        "HK": "香港", "TH": "タイ", "SG": "シンガポール", "PH": "フィリピン",
        "MY": "マレーシア", "AE": "UAE", "TR": "トルコ", "MV": "モルディブ",
        "MX": "メキシコ", "VN": "ベトナム", "ID": "インドネシア", "EG": "エジプト",
        "KH": "カンボジア", "LK": "スリランカ", "IN": "インド", "CN": "中国",
    ]

    private var flag: String { Self.flagByCode[trip.countryCode] ?? "🏳️" }
    private var name: String { Self.nameByCode[trip.countryCode] ?? trip.countryCode }

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f
    }()

    var body: some View {
        HStack(spacing: 14) {

            // 国旗アイコン（角丸正方形）
            Text(flag)
                .font(.system(size: 32))
                .frame(width: 56, height: 56)
                .background(Color(.systemGray5))
                .clipShape(RoundedRectangle(cornerRadius: 14))

            // 国名・日程
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.headline)
                    .bold()
                Text("\(dateFormatter.string(from: trip.departureDate)) 〜 \(dateFormatter.string(from: trip.returnDate))")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // 残日数・状態
            if trip.daysUntilDeparture > 0 {
                VStack(alignment: .trailing, spacing: 1) {
                    Text("あと\(trip.daysUntilDeparture)日")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.primary)
                }
            } else if trip.isDeparted {
                Text("旅行中")
                    .font(.caption)
                    .bold()
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.12))
                    .cornerRadius(8)
            }

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlay(alignment: .topTrailing) {
            if isEditing && onDelete != nil {
                Button {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .red)
                }
                .offset(x: 8, y: -8)
            }
        }
        .onLongPressGesture {
            if onDelete != nil {
                withAnimation(.spring(response: 0.25)) { isEditing = true }
            }
        }
        .onTapGesture {
            if isEditing {
                withAnimation(.spring(response: 0.25)) { isEditing = false }
            } else {
                onTap?()
            }
        }
        .alert("旅行を削除", isPresented: $showDeleteAlert) {
            Button("削除", role: .destructive) { onDelete?(trip) }
            Button("キャンセル", role: .cancel) { isEditing = false }
        } message: {
            Text("この旅行を削除します。この操作は取り消せません。")
        }
    }
}

// MARK: - EmptyStateView

struct EmptyStateView: View {

    var body: some View {
        VStack(spacing: 16) {
            Text("✈️")
                .font(.system(size: 64))

            Text("旅行がまだ登録されていません")
                .font(.headline)
                .bold()

            Text("国旗をタップして旅行を追加してみよう")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

#Preview {
    let container = try! ModelContainer(
        for: SDTrip.self, SDTodo.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    HomeView()
        .environmentObject(TripStore(modelContext: container.mainContext))
        .modelContainer(container)
}
