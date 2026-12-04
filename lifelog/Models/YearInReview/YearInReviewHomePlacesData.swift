import Foundation

nonisolated struct YearInReviewHomePlacesData: Equatable, Sendable {
    let topPlaces: [YearInReviewRankedPlace]
    let topVisitTags: [YearInReviewRankedVisitTag]
}

nonisolated struct YearInReviewRankedPlace: Equatable, Sendable, Identifiable {
    let id: String
    let name: String
    let visitCount: Int
    let dominantTagName: String?
    let dominantTagColorHex: String?
    let latitude: Double
    let longitude: Double
}

nonisolated struct YearInReviewRankedVisitTag: Equatable, Sendable, Identifiable {
    let name: String
    let count: Int
    let colorHex: String?

    var id: String { name }
}
