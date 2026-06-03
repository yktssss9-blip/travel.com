// Views_AddTripSheet.swift
// travel.com

import SwiftUI

struct AddTripSheet: View {

    let country: OrbitCountry
    let existingTripCount: Int

    @State private var departureDate = Date()
    @State private var returnDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
    @State private var showPaywall = false

    @EnvironmentObject var tripStore: TripStore
    @EnvironmentObject var subscriptionService: SubscriptionService
    @Environment(\.dismiss) private var dismiss

    private var isSecondTrip: Bool {
        !subscriptionService.isPremium && existingTripCount >= 1
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text(country.flag)
                            .font(.system(size: 36))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(country.nameJa)
                                .font(.headline)
                            Text(country.id)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("旅行日程") {
                    DatePicker(
                        "出発日",
                        selection: $departureDate,
                        displayedComponents: .date
                    )
                    .onChange(of: departureDate) { _, newDeparture in
                        if returnDate < newDeparture {
                            returnDate = Calendar.current.date(
                                byAdding: .day, value: 7, to: newDeparture
                            )!
                        }
                    }

                    DatePicker(
                        "帰国日",
                        selection: $returnDate,
                        in: departureDate...,
                        displayedComponents: .date
                    )
                }

                Section {
                    Button {
                        if isSecondTrip {
                            showPaywall = true
                        } else {
                            registerTrip()
                        }
                    } label: {
                        Label("旅行を登録する", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                            .font(.headline)
                    }
                }
            }
            .navigationTitle("旅行を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("キャンセル") { dismiss() }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PremiumPaywallSheet()
            }
        }
    }

    private func registerTrip() {
        let trip = Trip(
            id: UUID().uuidString,
            countryCode: country.id,
            departureDate: departureDate,
            returnDate: returnDate
        )
        tripStore.addTrip(trip)
        dismiss()
    }
}

#Preview {
    AddTripSheet(
        country: OrbitCountry(id: "FR", flag: "🇫🇷", nameJa: "フランス"),
        existingTripCount: 0
    )
}
