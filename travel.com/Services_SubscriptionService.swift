// Services_SubscriptionService.swift
// travel.com

import Foundation
import Combine

// import RevenueCat

private let revenueCatAPIKey = "appl_XXXXXXXX"
private let entitlementID = "premium"

@MainActor
class SubscriptionService: ObservableObject {
    @Published var isPremium: Bool = false

    static let shared = SubscriptionService()
    private init() {}

    func configure() {
        // Purchases.configure(withAPIKey: revenueCatAPIKey)
    }

    func checkEntitlement() async {
        // guard let customerInfo = try? await Purchases.shared.customerInfo() else { return }
        // isPremium = customerInfo.entitlements[entitlementID]?.isActive == true
        // isPremium = true // placeholder（RevenueCat実装後に差し替え）
    }

    func purchase() async throws {
        // let offerings = try await Purchases.shared.offerings()
        // guard let package = offerings.current?.availablePackages.first else {
        //     throw SubscriptionError.noOfferings
        // }
        // let result = try await Purchases.shared.purchase(package: package)
        // isPremium = result.customerInfo.entitlements[entitlementID]?.isActive == true
    }

    func restorePurchases() async throws {
        // let customerInfo = try await Purchases.shared.restorePurchases()
        // isPremium = customerInfo.entitlements[entitlementID]?.isActive == true
    }

    func canAddTrip(currentActiveTrips: Int) -> Bool {
        if isPremium { return true }
        return currentActiveTrips < 1
    }
}

enum SubscriptionError: LocalizedError {
    case noOfferings

    var errorDescription: String? {
        switch self {
        case .noOfferings: return "購入可能なプランが見つかりませんでした。"
        }
    }
}
