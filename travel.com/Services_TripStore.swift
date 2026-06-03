// Services_TripStore.swift
// travel.com

import Combine
import SwiftData
import SwiftUI

@MainActor
final class TripStore: ObservableObject {
    @Published var trips: [Trip] = []

    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadTrips()
    }

    func addTrip(_ trip: Trip) {
        let sdTrip = SDTrip(
            recordName: trip.id,
            countryCode: trip.countryCode,
            departureDate: trip.departureDate,
            returnDate: trip.returnDate
        )
        modelContext.insert(sdTrip)
        try? modelContext.save()
        trips.append(trip)
    }

    func deleteTrip(_ trip: Trip) {
        let id = trip.id
        let descriptor = FetchDescriptor<SDTrip>(predicate: #Predicate { $0.recordName == id })
        if let sdTrip = try? modelContext.fetch(descriptor).first {
            modelContext.delete(sdTrip)
            try? modelContext.save()
        }
        trips.removeAll { $0.id == trip.id }
    }

    private func loadTrips() {
        let descriptor = FetchDescriptor<SDTrip>(
            sortBy: [SortDescriptor(\.departureDate)]
        )
        let sdTrips = (try? modelContext.fetch(descriptor)) ?? []
        trips = sdTrips.map { $0.toTrip() }
    }
}
