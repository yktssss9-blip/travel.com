// App_AppEnvironment.swift
// travel.com

import Combine
import SwiftUI
import SwiftData

@MainActor
final class NavigationState: ObservableObject {
    @Published var selectedTab: Int = 0
    @Published var selectedTripId: String? = nil
}

@main
struct TravelComApp: App {
    let modelContainer: ModelContainer
    @StateObject private var subscriptionService = SubscriptionService.shared
    @StateObject private var tripStore: TripStore
    @StateObject private var navigationState = NavigationState()

    init() {
        do {
            let schema = Schema([
                SDTrip.self,
                SDTodo.self,
                CachedCountry.self,
                CachedTemplate.self,
            ])
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            let container = try ModelContainer(for: schema, configurations: [modelConfiguration])
            modelContainer = container
            _tripStore = StateObject(wrappedValue: TripStore(modelContext: container.mainContext))
        } catch {
            fatalError("ModelContainerの初期化に失敗しました: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .task { await subscriptionService.checkEntitlement() }
        }
        .modelContainer(modelContainer)
        .environmentObject(subscriptionService)
        .environmentObject(tripStore)
        .environmentObject(navigationState)
    }
}
