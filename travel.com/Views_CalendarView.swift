// Views_CalendarView.swift
// travel.com

import SwiftData
import SwiftUI

// MARK: - Event Model

private struct CalendarEvent: Identifiable {
    enum Kind {
        case departure, arrival, todo

        var color: Color {
            switch self {
            case .departure: return .accentColor
            case .arrival:   return .green
            case .todo:      return .orange
            }
        }
    }

    let id: String
    let date: Date
    let kind: Kind
    let flag: String
    let countryName: String
    let title: String
    let trip: Trip
}

// MARK: - CalendarView

struct CalendarView: View {

    @EnvironmentObject var tripStore: TripStore
    @State private var currentMonth = Date()
    @State private var selectedDate: Date?
    @State private var completedIds: Set<String> = []

    private let calendar = Calendar.current
    private let weekdaySymbols = ["日", "月", "火", "水", "木", "金", "土"]

    private static let flagByCode = Dictionary(
        uniqueKeysWithValues: CountryOrbitView.countries.map { ($0.id, $0.flag) }
    )
    private static let nameByCode = Dictionary(
        uniqueKeysWithValues: CountryOrbitView.countries.map { ($0.id, $0.nameJa) }
    )
    private static let schengenCodes: Set<String> = [
        "FR", "IT", "ES", "DE", "NL", "BE", "AT", "PT", "GR", "CZ", "CH"
    ]

    // MARK: - Data

    private var allEvents: [CalendarEvent] {
        var events: [CalendarEvent] = []
        for trip in tripStore.trips {
            let flag = Self.flagByCode[trip.countryCode] ?? "🏳️"
            let name = Self.nameByCode[trip.countryCode] ?? trip.countryCode
            events.append(CalendarEvent(
                id: "\(trip.id)-dep", date: trip.departureDate,
                kind: .departure, flag: flag, countryName: name, title: "出発", trip: trip
            ))
            events.append(CalendarEvent(
                id: "\(trip.id)-ret", date: trip.returnDate,
                kind: .arrival, flag: flag, countryName: name, title: "帰国", trip: trip
            ))
            events += todoEvents(for: trip, flag: flag, name: name)
        }
        return events.sorted { $0.date < $1.date }
    }

    private func todoEvents(for trip: Trip, flag: String, name: String) -> [CalendarEvent] {
        let templateId: String
        if Self.schengenCodes.contains(trip.countryCode) {
            templateId = "schengen"
        } else {
            let nameJa = Self.nameByCode[trip.countryCode] ?? ""
            guard let res = try? JSONLoader.loadBundle(CountriesResponse.self, fileName: "countries"),
                  let matched = res.countries.first(where: { $0.countryNameJa == nameJa })
            else { return [] }
            templateId = matched.templateId
        }
        guard let res = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: "templates"),
              let template = res.templates.first(where: { $0.templateId == templateId })
        else { return [] }

        return template.requiredItems.compactMap { dto -> CalendarEvent? in
            let item = dto.toTemplateItem()
            guard item.isActive else { return nil }
            let daysBack = item.notifyDaysBefore ?? 7
            guard let due = calendar.date(byAdding: .day, value: -daysBack, to: trip.departureDate) else { return nil }
            return CalendarEvent(
                id: "\(trip.id)-todo-\(item.id)", date: due,
                kind: .todo, flag: flag, countryName: name, title: item.title, trip: trip
            )
        }
    }

    private var monthEvents: [CalendarEvent] {
        allEvents.filter { calendar.isDate($0.date, equalTo: currentMonth, toGranularity: .month) }
    }

    private func events(on date: Date) -> [CalendarEvent] {
        allEvents.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    private var monthTitle: String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "ja_JP")
        fmt.dateFormat = "yyyy年M月"
        return fmt.string(from: currentMonth)
    }

    private func resolveTemplateItem(from event: CalendarEvent) -> TemplateItem? {
        let prefix = "\(event.trip.id)-todo-"
        guard event.id.hasPrefix(prefix) else { return nil }
        let itemId = String(event.id.dropFirst(prefix.count))

        let templateId: String
        if Self.schengenCodes.contains(event.trip.countryCode) {
            templateId = "schengen"
        } else {
            let nameJa = Self.nameByCode[event.trip.countryCode] ?? ""
            guard let res = try? JSONLoader.loadBundle(CountriesResponse.self, fileName: "countries"),
                  let matched = res.countries.first(where: { $0.countryNameJa == nameJa })
            else { return nil }
            templateId = matched.templateId
        }
        guard let res = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: "templates"),
              let template = res.templates.first(where: { $0.templateId == templateId }),
              let dto = template.requiredItems.first(where: { $0.id == itemId })
        else { return nil }
        return dto.toTemplateItem()
    }

    private func daysInMonth() -> [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: currentMonth),
              let first = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))
        else { return [] }
        let offset = calendar.component(.weekday, from: first) - 1
        var days: [Date?] = Array(repeating: nil, count: offset)
        for day in range {
            if let d = calendar.date(byAdding: .day, value: day - 1, to: first) { days.append(d) }
        }
        while days.count % 7 != 0 { days.append(nil) }
        return days
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {

                    // 月ナビゲーション
                    HStack {
                        Button {
                            currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth)!
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title3)
                                .foregroundStyle(.primary)
                                .padding(8)
                        }

                        Spacer()

                        Text(monthTitle)
                            .font(.headline)

                        Spacer()

                        Button {
                            currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth)!
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.title3)
                                .foregroundStyle(.primary)
                                .padding(8)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 4)

                    // 曜日ヘッダー
                    HStack(spacing: 0) {
                        ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { i, sym in
                            Text(sym)
                                .font(.caption2)
                                .bold()
                                .foregroundStyle(i == 0 ? .red : i == 6 ? .blue : .secondary)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 4)

                    // カレンダーグリッド
                    let days = daysInMonth()
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7),
                        spacing: 0
                    ) {
                        ForEach(Array(days.enumerated()), id: \.offset) { index, date in
                            if let date {
                                let dayEvents = events(on: date)
                                DayCell(
                                    date: date,
                                    isToday: calendar.isDateInToday(date),
                                    events: dayEvents,
                                    weekdayIndex: index % 7,
                                    onTap: dayEvents.contains(where: { $0.kind == .todo })
                                        ? { selectedDate = date } : nil
                                )
                            } else {
                                Color.clear.frame(height: 52)
                            }
                        }
                    }
                    .padding(.horizontal, 4)

                    // 月の予定リスト
                    VStack(spacing: 0) {
                        HStack {
                            Text("\(calendar.component(.month, from: currentMonth))月の予定（\(monthEvents.count)件）")
                                .font(.subheadline)
                                .bold()
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                        .padding(.horizontal)
                        .padding(.top, 24)
                        .padding(.bottom, 12)

                        if monthEvents.isEmpty {
                            VStack(spacing: 12) {
                                Image(systemName: "calendar.badge.checkmark")
                                    .font(.system(size: 40))
                                    .foregroundStyle(.secondary)
                                Text("この月の予定はありません")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 48)
                        } else {
                            VStack(spacing: 0) {
                                ForEach(Array(monthEvents.enumerated()), id: \.element.id) { i, event in
                                    EventRow(
                                        event: event,
                                        onTap: event.kind == .todo ? { selectedDate = event.date } : nil
                                    )
                                    if i < monthEvents.count - 1 {
                                        Divider().padding(.leading, 72)
                                    }
                                }
                            }
                            .background(Color(.systemBackground))
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 2)
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("カレンダー")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: Binding(
                get: { selectedDate != nil },
                set: { if !$0 { selectedDate = nil } }
            )) {
                if let date = selectedDate {
                    DayEventSheet(
                        date: date,
                        events: events(on: date),
                        resolveItem: resolveTemplateItem(from:),
                        completedIds: $completedIds
                    )
                }
            }
        }
    }
}

// MARK: - DayCell

private struct DayCell: View {

    let date: Date
    let isToday: Bool
    let events: [CalendarEvent]
    let weekdayIndex: Int
    var onTap: (() -> Void)? = nil

    private var dayNumber: Int { Calendar.current.component(.day, from: date) }

    private var textColor: Color {
        if weekdayIndex == 0 { return .red }
        if weekdayIndex == 6 { return .blue }
        return .primary
    }

    // 出発・帰国を優先して表示するメインイベント
    private var mainTripEvent: CalendarEvent? {
        events.first(where: { $0.kind == .departure || $0.kind == .arrival })
    }

    private var hasTodo: Bool {
        events.contains(where: { $0.kind == .todo })
    }

    var body: some View {
        ZStack(alignment: .topLeading) {

            if let event = mainTripEvent {
                // 参考UIスタイル：大きな国旗アイコンがセルを占める
                VStack(spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(event.kind.color.opacity(0.13))
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)

                        Text(event.flag)
                            .font(.system(size: 24))
                    }

                    // Todoドット（出発・帰国と同日の場合）
                    if hasTodo {
                        Circle()
                            .fill(CalendarEvent.Kind.todo.color)
                            .frame(width: 5, height: 5)
                            .padding(.top, 3)
                    } else {
                        Spacer().frame(height: 8)
                    }
                }

                // 日付数字（左上）
                Text("\(dayNumber)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(isToday ? Color.accentColor : textColor)
                    .padding(.top, 3)
                    .padding(.leading, 5)

            } else {
                // イベントなし：通常の日付表示
                VStack(spacing: 4) {
                    Text("\(dayNumber)")
                        .font(.system(size: 14, weight: isToday ? .bold : .regular))
                        .foregroundStyle(isToday ? .white : textColor)
                        .frame(width: 28, height: 28)
                        .background(
                            Group {
                                if isToday { Circle().fill(Color.accentColor) }
                                else { Color.clear }
                            }
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)

                    // Todoドット
                    if hasTodo {
                        Circle()
                            .fill(CalendarEvent.Kind.todo.color)
                            .frame(width: 5, height: 5)
                    } else {
                        Spacer().frame(height: 5)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 58)
        .contentShape(Rectangle())
        .onTapGesture { onTap?() }
    }
}

// MARK: - EventRow

private struct EventRow: View {

    let event: CalendarEvent
    var onTap: (() -> Void)? = nil

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f
    }()

    private var daysUntilText: String? {
        let days = Calendar.current.dateComponents(
            [.day],
            from: Calendar.current.startOfDay(for: Date()),
            to: Calendar.current.startOfDay(for: event.date)
        ).day ?? 0
        if days < 0 { return nil }
        if days == 0 { return "今日" }
        return "あと\(days)日"
    }

    var body: some View {
        HStack(spacing: 14) {

            // 日付
            Text(Self.dateFormatter.string(from: event.date))
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 32, alignment: .center)

            // アイコン（参考UIの角丸正方形スタイル）
            ZStack {
                if event.kind == .todo {
                    Circle()
                        .fill(event.kind.color.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: "bell.fill")
                        .font(.body)
                        .foregroundStyle(event.kind.color)
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(event.kind.color.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Text(event.flag)
                        .font(.title2)
                }
            }

            // 詳細
            VStack(alignment: .leading, spacing: 2) {
                Text(event.countryName)
                    .font(.subheadline)
                    .bold()
                Text(event.title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // あとN日バッジ
            if let text = daysUntilText {
                Text(text)
                    .font(.caption)
                    .bold()
                    .foregroundStyle(event.kind.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(event.kind.color.opacity(0.1))
                    .cornerRadius(8)
            }

            Image(systemName: "chevron.right")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal)
        .padding(.vertical, 13)
        .contentShape(Rectangle())
        .onTapGesture { onTap?() }
    }
}

// MARK: - DayEventSheet

private struct DayEventSheet: View {

    let date: Date
    let events: [CalendarEvent]
    let resolveItem: (CalendarEvent) -> TemplateItem?
    @Binding var completedIds: Set<String>

    @Environment(\.dismiss) private var dismiss

    private static let titleFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M月d日（E）のTodo"
        return f
    }()

    private var todoEvents: [CalendarEvent] {
        events.filter { $0.kind == .todo }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(todoEvents) { event in
                    if let item = resolveItem(event) {
                        NavigationLink {
                            TodoDetailView(
                                item: item,
                                isCompleted: completedIds.contains(event.id),
                                onToggleComplete: {
                                    if completedIds.contains(event.id) {
                                        completedIds.remove(event.id)
                                    } else {
                                        completedIds.insert(event.id)
                                    }
                                }
                            )
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(CalendarEvent.Kind.todo.color.opacity(0.12))
                                        .frame(width: 40, height: 40)
                                    Text(event.flag)
                                        .font(.title3)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(event.title)
                                        .font(.subheadline)
                                        .bold()
                                    Text(event.countryName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if completedIds.contains(event.id) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            .navigationTitle(Self.titleFormatter.string(from: date))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: SDTrip.self, SDTodo.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    CalendarView()
        .environmentObject(TripStore(modelContext: container.mainContext))
}
