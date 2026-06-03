// App_RootTabView.swift
// travel.com

import SwiftUI

enum AppearanceMode: String, CaseIterable {
    case system = "system"
    case light  = "light"
    case dark   = "dark"

    var displayName: String {
        switch self {
        case .system: return "システム設定に従う"
        case .light:  return "ライト"
        case .dark:   return "ダーク"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}

struct RootTabView: View {

    @AppStorage("appearance_mode") private var appearanceMode: AppearanceMode = .dark
    @EnvironmentObject private var navigationState: NavigationState

    var body: some View {
        TabView(selection: $navigationState.selectedTab) {
            HomeView()
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }
                .tag(0)

            CalendarView()
                .tabItem {
                    Label("カレンダー", systemImage: "calendar")
                }
                .tag(1)

            TodoView()
                .tabItem {
                    Label("Todo", systemImage: "checkmark.circle.fill")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .preferredColorScheme(appearanceMode.colorScheme)
    }
}

#Preview {
    RootTabView()
}
