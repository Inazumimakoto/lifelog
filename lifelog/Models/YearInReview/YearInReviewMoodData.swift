import Foundation

nonisolated struct YearInReviewMoodData: Equatable, Sendable {
    let monthlyAverages: [YearInReviewMonthlyMood]
    let overallAverageMood: Double?
    let overallAverageCondition: Double?
    let brightestDay: YearInReviewBrightestDay?
}

nonisolated struct YearInReviewMonthlyMood: Equatable, Sendable, Identifiable {
    let month: Int
    let averageMood: Double?
    let averageCondition: Double?
    /// Entries with a recorded mood or condition.
    let entryCount: Int

    var id: Int { month }
}

nonisolated struct YearInReviewBrightestDay: Equatable, Sendable {
    let date: Date
    let mood: MoodLevel?
    let conditionScore: Int?
    let photoPath: String?
    let isVideo: Bool
    let locationNames: [String]
}
