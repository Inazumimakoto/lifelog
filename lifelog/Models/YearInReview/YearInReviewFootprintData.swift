import Foundation

nonisolated struct YearInReviewFootprintData: Equatable, Sendable {
    let uniqueSpotCount: Int
    let totalVisitCount: Int
    /// All spots, ordered by first visit day, visit count descending, name, and ID.
    let monthlyPins: [YearInReviewFootprintPin]
    let monthlyCumulativeCounts: [Int]
    let farthestSpot: YearInReviewFarthestSpot?
    let finalMonth: Int
}

nonisolated struct YearInReviewFootprintPin: Equatable, Sendable, Identifiable {
    let id: String
    let name: String
    let latitude: Double
    let longitude: Double
    let firstVisitMonth: Int
    /// The start of the first visit day in the review calendar.
    let firstVisitDate: Date
    let visitMonths: [Int]
    let visitCount: Int
    let primaryTagName: String?
    let primaryTagColorHex: String?
}

nonisolated struct YearInReviewFarthestSpot: Equatable, Sendable {
    let name: String
    let distanceKm: Double
    let visitDate: Date
    let latitude: Double
    let longitude: Double
}
