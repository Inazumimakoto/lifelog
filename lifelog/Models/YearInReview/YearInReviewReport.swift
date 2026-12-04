import Foundation

nonisolated struct YearInReviewReport: Equatable, Sendable {
    let year: Int
    let periodStart: Date
    /// The last whole second of the final included day, for display.
    let periodEnd: Date
    /// Use this boundary for comparisons and queries.
    let periodEndExclusive: Date
    let isYearInProgress: Bool
    let activeDaysCount: Int
    let slides: [YearInReviewSlide]

    var hasAnyData: Bool { !slides.isEmpty }
}
