// Views_TodoView.swift
// travel.com

import SwiftData
import SwiftUI

private struct MockTodoItem: Identifiable {
    let id: String
    var title: String
    var category: TodoCategory
    var dueDate: Date
    var completed: Bool
    var isOverdue: Bool
    let isActive: Bool
    var isCustom: Bool = false
}

struct TodoView: View {

    @EnvironmentObject var tripStore: TripStore
    @EnvironmentObject private var navigationState: NavigationState

    @State private var selectedTripIndex = 0
    @State private var completedIds: Set<String> = []
    @State private var customItemsByTrip: [String: [MockTodoItem]] = [:]
    @State private var hiddenIds: Set<String> = []
    @State private var editingCustomItem: MockTodoItem? = nil
    @State private var showAddItemSheet = false
    @State private var addItemCategory: TodoCategory = .luggage
    @State private var tripToDelete: Trip? = nil
    @State private var showDeleteTripAlert = false
    @State private var shareImage: UIImage? = nil
    @State private var isGeneratingShare = false

    private var selectedTrip: Trip? {
        guard selectedTripIndex < tripStore.trips.count else { return nil }
        return tripStore.trips[selectedTripIndex]
    }

    private var allTodos: [MockTodoItem] {
        guard let trip = selectedTrip else { return [] }
        let base = loadTemplateItems(for: trip)
            .filter { !hiddenIds.contains($0.id) }
            .map { item in
                var copy = item
                copy.completed = completedIds.contains(item.id)
                return copy
            }
        let custom = (customItemsByTrip[trip.id] ?? []).map { item in
            var copy = item
            copy.completed = completedIds.contains(item.id)
            return copy
        }
        return base + custom
    }

    private static let schengenCodes: Set<String> = [
        "FR", "IT", "ES", "DE", "NL", "BE", "AT", "PT", "GR", "CZ", "CH"
    ]

    private func primaryOfficialURL(for trip: Trip) -> URL? {
        guard let templateId = resolveTemplateId(for: trip),
              let res = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: "templates"),
              let template = res.templates.first(where: { $0.templateId == templateId })
        else { return nil }
        return template.requiredItems
            .filter { $0.isActive }
            .compactMap { URL(string: $0.officialURL ?? "") }
            .first
    }

    private func resolveTemplateId(for trip: Trip) -> String? {
        if Self.schengenCodes.contains(trip.countryCode) { return "schengen" }
        let nameJa = CountryOrbitView.countries.first { $0.id == trip.countryCode }?.nameJa ?? ""
        guard let res = try? JSONLoader.loadBundle(CountriesResponse.self, fileName: "countries"),
              let matched = res.countries.first(where: { $0.countryNameJa == nameJa })
        else { return nil }
        return matched.templateId
    }

    private func realTemplateItem(for todo: MockTodoItem) -> TemplateItem {
        if let trip = selectedTrip,
           let templateId = resolveTemplateId(for: trip),
           let res = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: "templates"),
           let template = res.templates.first(where: { $0.templateId == templateId }) {
            let prefix = "\(trip.id)-"
            let itemId = todo.id.hasPrefix(prefix) ? String(todo.id.dropFirst(prefix.count)) : todo.id
            if let matched = template.requiredItems.first(where: { $0.id == itemId }) {
                return matched.toTemplateItem()
            }
        }
        return TemplateItem(
            id: todo.id,
            title: todo.title,
            description: todo.isCustom ? "カスタムTodoです。" : "",
            category: todo.category,
            officialURL: nil,
            costUSD: nil,
            processingDaysMax: nil,
            validityMonths: nil,
            notifyDaysBefore: nil,
            isActive: todo.isActive,
            inactiveReason: nil
        )
    }

    private func loadTemplateItems(for trip: Trip) -> [MockTodoItem] {
        guard let templateId = resolveTemplateId(for: trip),
              let templatesRes = try? JSONLoader.loadBundle(TemplatesResponse.self, fileName: "templates"),
              let template = templatesRes.templates.first(where: { $0.templateId == templateId })
        else { return [] }

        let cal = Calendar.current
        let today = Date()
        return template.requiredItems.map { dto in
            let item = dto.toTemplateItem()
            let dueDate: Date
            if let days = item.processingDaysMax {
                dueDate = cal.date(byAdding: .day, value: -days, to: trip.departureDate) ?? trip.departureDate
            } else if let notify = item.notifyDaysBefore {
                dueDate = cal.date(byAdding: .day, value: -notify, to: trip.departureDate) ?? trip.departureDate
            } else {
                dueDate = cal.date(byAdding: .day, value: -7, to: trip.departureDate) ?? trip.departureDate
            }
            return MockTodoItem(
                id: "\(trip.id)-\(item.id)",
                title: item.title,
                category: item.category,
                dueDate: dueDate,
                completed: false,
                isOverdue: item.isActive && dueDate < today,
                isActive: item.isActive
            )
        }
    }

    private func toggleCompleted(_ id: String) {
        if completedIds.contains(id) {
            completedIds.remove(id)
        } else {
            completedIds.insert(id)
        }
    }

    private func addCustomItem(title: String, category: TodoCategory, dueDate: Date) {
        guard let trip = selectedTrip else { return }
        let newItem = MockTodoItem(
            id: UUID().uuidString,
            title: title,
            category: category,
            dueDate: dueDate,
            completed: false,
            isOverdue: dueDate < Date(),
            isActive: true,
            isCustom: true
        )
        customItemsByTrip[trip.id, default: []].append(newItem)
    }

    private func updateCustomItem(_ updated: MockTodoItem) {
        guard let trip = selectedTrip,
              var items = customItemsByTrip[trip.id],
              let idx = items.firstIndex(where: { $0.id == updated.id })
        else { return }
        var item = updated
        item.isOverdue = item.isActive && item.dueDate < Date()
        items[idx] = item
        customItemsByTrip[trip.id] = items
    }

    private func deleteCustomItem(id: String) {
        guard let trip = selectedTrip else { return }
        customItemsByTrip[trip.id]?.removeAll { $0.id == id }
        completedIds.remove(id)
    }

    private var activeTodos: [MockTodoItem] { allTodos.filter { $0.isActive } }
    private var inactiveTodos: [MockTodoItem] { allTodos.filter { !$0.isActive } }

    private func activeTodos(for category: TodoCategory) -> [MockTodoItem] {
        activeTodos.filter { $0.category == category }
    }

    private static let flagByCode: [String: String] = Dictionary(
        uniqueKeysWithValues: CountryOrbitView.countries.map { ($0.id, $0.flag) }
    )
    private static let nameByCode: [String: String] = Dictionary(
        uniqueKeysWithValues: CountryOrbitView.countries.map { ($0.id, $0.nameJa) }
    )

    private func buildShareCardData() -> TripShareCardData? {
        guard let trip = selectedTrip else { return nil }
        let countryName = Self.nameByCode[trip.countryCode] ?? trip.countryCode
        let countryFlag = Self.flagByCode[trip.countryCode] ?? "🏳️"
        var sections: [TripShareCardData.Section] = []
        for category in TodoCategory.allCases {
            let items = activeTodos.filter { $0.category == category }
            guard !items.isEmpty else { continue }
            sections.append(TripShareCardData.Section(
                category: category,
                items: items.map { TripShareCardData.Item(title: $0.title, completed: $0.completed) }
            ))
        }
        let completedCount = activeTodos.filter { $0.completed }.count
        return TripShareCardData(
            countryName: countryName,
            countryFlag: countryFlag,
            departureDate: trip.departureDate,
            daysUntilDeparture: trip.daysUntilDeparture,
            sections: sections,
            completedCount: completedCount,
            totalCount: activeTodos.count
        )
    }

    @MainActor
    private func generateShareImage() async {
        guard let data = buildShareCardData() else { return }
        isGeneratingShare = true
        defer { isGeneratingShare = false }
        let renderer = ImageRenderer(content: TripShareCard(data: data))
        renderer.scale = 3.0
        shareImage = renderer.uiImage
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                if tripStore.trips.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "airplane.circle")
                            .font(.system(size: 64))
                            .foregroundStyle(.secondary)
                        Text("旅行が登録されていません")
                            .font(.headline)
                        Text("ホーム画面から旅行を追加してください")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                    Spacer()
                } else {

                // 旅行タブ（横スクロール）
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(tripStore.trips.enumerated()), id: \.element.id) { index, trip in
                            let isSelected = index == selectedTripIndex
                            Button {
                                selectedTripIndex = index
                            } label: {
                                HStack(spacing: 6) {
                                    Text(Self.flagByCode[trip.countryCode] ?? "🏳️")
                                    Text(Self.nameByCode[trip.countryCode] ?? trip.countryCode)
                                        .font(.subheadline)
                                        .bold()
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                                .foregroundStyle(isSelected ? .white : .primary)
                                .cornerRadius(20)
                            }
                            .contextMenu {
                                Button(role: .destructive) {
                                    tripToDelete = trip
                                    showDeleteTripAlert = true
                                } label: {
                                    Label("旅行を削除", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }

                // 出発残日数バナー
                if let trip = selectedTrip {
                    DepartureCountdownBanner(trip: trip)
                }

                // 公式入国情報リンク
                if let trip = selectedTrip, let url = primaryOfficialURL(for: trip) {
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
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .foregroundStyle(.white)
                    }
                }

                // Todo一覧
                List {
                    ForEach(TodoCategory.allCases, id: \.self) { category in
                        let items = activeTodos(for: category)
                        Section {
                            ForEach(items) { item in
                                NavigationLink {
                                    TodoDetailView(
                                        item: realTemplateItem(for: item),
                                        isCompleted: item.completed,
                                        onToggleComplete: { toggleCompleted(item.id) }
                                    )
                                } label: {
                                    TodoCell(item: item) { toggleCompleted(item.id) }
                                }
                                .buttonStyle(.plain)
                                .swipeActions(edge: .trailing, allowsFullSwipe: item.isCustom) {
                                    if item.isCustom {
                                        Button(role: .destructive) {
                                            deleteCustomItem(id: item.id)
                                        } label: {
                                            Label("削除", systemImage: "trash")
                                        }
                                    } else {
                                        Button {
                                            hiddenIds.insert(item.id)
                                        } label: {
                                            Label("非表示", systemImage: "eye.slash")
                                        }
                                        .tint(.orange)
                                    }
                                }
                                .swipeActions(edge: .leading, allowsFullSwipe: false) {
                                    if item.isCustom {
                                        Button {
                                            editingCustomItem = item
                                        } label: {
                                            Label("編集", systemImage: "pencil")
                                        }
                                        .tint(.blue)
                                    }
                                }
                            }
                        } header: {
                            HStack {
                                Label(category.displayName, systemImage: category.systemImageName)
                                    .font(.subheadline)
                                    .bold()
                                    .foregroundStyle(.primary)
                                Spacer()
                                Button {
                                    addItemCategory = category
                                    showAddItemSheet = true
                                } label: {
                                    Image(systemName: "plus.circle")
                                        .font(.subheadline)
                                }
                            }
                        }
                    }

                    if !inactiveTodos.isEmpty {
                        Section {
                            ForEach(inactiveTodos) { item in
                                NavigationLink {
                                    TodoDetailView(
                                        item: realTemplateItem(for: item),
                                        isCompleted: item.completed,
                                        onToggleComplete: { toggleCompleted(item.id) }
                                    )
                                } label: {
                                    TodoCell(item: item, isInactive: true) { toggleCompleted(item.id) }
                                }
                                .buttonStyle(.plain)
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button {
                                        hiddenIds.insert(item.id)
                                    } label: {
                                        Label("非表示", systemImage: "eye.slash")
                                    }
                                    .tint(.orange)
                                }
                            }
                        } header: {
                            Label("現在は不要", systemImage: "xmark.circle")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                } // else
            }
            .onChange(of: tripStore.trips.count) { _, newCount in
                if selectedTripIndex >= newCount {
                    selectedTripIndex = max(0, newCount - 1)
                }
            }
            .onChange(of: navigationState.selectedTripId) { _, tripId in
                guard let tripId else { return }
                if let idx = tripStore.trips.firstIndex(where: { $0.id == tripId }) {
                    selectedTripIndex = idx
                }
                navigationState.selectedTripId = nil
            }
            .navigationTitle("Todo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await generateShareImage() }
                    } label: {
                        if isGeneratingShare {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "square.and.arrow.up")
                        }
                    }
                    .disabled(selectedTrip == nil || isGeneratingShare)
                }
            }
            .alert("旅行を削除", isPresented: $showDeleteTripAlert) {
                Button("削除", role: .destructive) {
                    if let trip = tripToDelete {
                        tripStore.deleteTrip(trip)
                    }
                    tripToDelete = nil
                }
                Button("キャンセル", role: .cancel) {
                    tripToDelete = nil
                }
            } message: {
                if let trip = tripToDelete {
                    let name = Self.nameByCode[trip.countryCode] ?? trip.countryCode
                    Text("\(name)の旅行を削除します。この操作は取り消せません。")
                }
            }
            .sheet(isPresented: $showAddItemSheet) {
                AddTodoSheet(initialCategory: addItemCategory) { title, category, dueDate in
                    addCustomItem(title: title, category: category, dueDate: dueDate)
                }
            }
            .sheet(item: $editingCustomItem) { item in
                EditTodoSheet(item: item) { updated in
                    updateCustomItem(updated)
                }
            }
            .sheet(isPresented: Binding(
                get: { shareImage != nil },
                set: { if !$0 { shareImage = nil } }
            )) {
                if let img = shareImage {
                    ActivityViewController(activityItems: [img])
                        .presentationDetents([.medium, .large])
                }
            }
        }
    }
}

// MARK: - DepartureCountdownBanner

private struct DepartureCountdownBanner: View {

    let trip: Trip

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f
    }()

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "airplane.departure")
                .font(.title3)
                .foregroundStyle(.white)

            if trip.daysUntilDeparture > 0 {
                VStack(alignment: .leading, spacing: 2) {
                    Text("出発まで あと \(trip.daysUntilDeparture) 日")
                        .font(.subheadline)
                        .bold()
                        .foregroundStyle(.white)
                    Text("\(dateFormatter.string(from: trip.departureDate)) 出発")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }
            } else {
                Text("旅行中！よい旅を 🎉")
                    .font(.subheadline)
                    .bold()
                    .foregroundStyle(.white)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.accentColor)
    }
}

// MARK: - TodoCell

private struct TodoCell: View {

    let item: MockTodoItem
    var isInactive: Bool = false
    var onToggle: (() -> Void)? = nil

    @State private var passportManager = PassportManager()

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ja_JP")
        f.dateFormat = "M/d"
        return f
    }()

    var body: some View {
        HStack(spacing: 12) {
            Button {
                onToggle?()
            } label: {
                Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isInactive ? Color.secondary : item.completed ? Color.green : Color.accentColor)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.subheadline)
                    .strikethrough(item.completed)
                    .foregroundStyle(isInactive || item.completed ? .secondary : .primary)

                HStack(spacing: 6) {
                    Text(dateFormatter.string(from: item.dueDate))
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(item.category.displayName)
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(.systemGray5))
                        .cornerRadius(4)
                }

                if item.id.contains("passport"), let days = passportManager.daysUntilExpiry {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.text")
                            .font(.caption2)
                        Text(days < 0 ? "期限切れ" : "残存 \(days)日")
                            .font(.caption)
                    }
                    .foregroundStyle(passportDaysColor(days: days))
                }
            }

            Spacer()

            if item.isOverdue && !item.completed && !isInactive {
                Label("今すぐ確認", systemImage: "exclamationmark.triangle.fill")
                    .font(.caption2)
                    .bold()
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red)
                    .cornerRadius(6)
            }
        }
        .opacity(isInactive ? 0.6 : 1.0)
    }

    private func passportDaysColor(days: Int) -> Color {
        if days < 0 { return .red }
        if days <= 90 { return .red }
        if days <= 180 { return .orange }
        return .secondary
    }
}

// MARK: - AddTodoSheet

private struct AddTodoSheet: View {

    let initialCategory: TodoCategory
    var onAdd: (String, TodoCategory, Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var category: TodoCategory
    @State private var dueDate = Date()

    init(initialCategory: TodoCategory, onAdd: @escaping (String, TodoCategory, Date) -> Void) {
        self.initialCategory = initialCategory
        self.onAdd = onAdd
        self._category = State(initialValue: initialCategory)
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("タイトル") {
                    TextField("例: 充電器、変換プラグ", text: $title)
                }
                Section("カテゴリ") {
                    Picker("カテゴリ", selection: $category) {
                        ForEach(TodoCategory.allCases, id: \.self) { cat in
                            Label(cat.displayName, systemImage: cat.systemImageName).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }
                Section("期日") {
                    DatePicker("期日", selection: $dueDate, displayedComponents: .date)
                        .environment(\.locale, Locale(identifier: "ja_JP"))
                }
            }
            .navigationTitle("Todoを追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") {
                        onAdd(title.trimmingCharacters(in: .whitespaces), category, dueDate)
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}

// MARK: - EditTodoSheet

private struct EditTodoSheet: View {

    let item: MockTodoItem
    var onSave: (MockTodoItem) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var title: String
    @State private var category: TodoCategory
    @State private var dueDate: Date

    init(item: MockTodoItem, onSave: @escaping (MockTodoItem) -> Void) {
        self.item = item
        self.onSave = onSave
        self._title = State(initialValue: item.title)
        self._category = State(initialValue: item.category)
        self._dueDate = State(initialValue: item.dueDate)
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("タイトル") {
                    TextField("タイトル", text: $title)
                }
                Section("カテゴリ") {
                    Picker("カテゴリ", selection: $category) {
                        ForEach(TodoCategory.allCases, id: \.self) { cat in
                            Label(cat.displayName, systemImage: cat.systemImageName).tag(cat)
                        }
                    }
                    .pickerStyle(.menu)
                }
                Section("期日") {
                    DatePicker("期日", selection: $dueDate, displayedComponents: .date)
                        .environment(\.locale, Locale(identifier: "ja_JP"))
                }
            }
            .navigationTitle("Todoを編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        var updated = item
                        updated.title = title.trimmingCharacters(in: .whitespaces)
                        updated.category = category
                        updated.dueDate = dueDate
                        onSave(updated)
                        dismiss()
                    }
                    .disabled(!isValid)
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
    TodoView()
        .environmentObject(TripStore(modelContext: container.mainContext))
        .modelContainer(container)
}
