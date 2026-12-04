import Foundation

nonisolated struct YearInReviewStepsData: Equatable, Sendable {
    let totalSteps: Int
    let recordedDays: Int
    let averageDailySteps: Int
    let estimatedDistanceKm: Double
    let distanceComparison: YearInReviewDistanceComparison
    let mostWalkedDay: YearInReviewMostWalkedDay?
}

nonisolated enum YearInReviewDistanceComparison: Equatable, Sendable {
    case yamanoteLoops(count: Double)
    case tokyoOsakaTrips(count: Double)
    case japanLengthPercent(percent: Double)
    case fullMarathons(count: Double)
    case earthCircumferencePercent(percent: Double, marathons: Double)
}

nonisolated struct YearInReviewMostWalkedDay: Equatable, Sendable {
    let date: Date
    let steps: Int
    let photoPath: String?
    let isVideo: Bool
    let locationNames: [String]
    let diarySnippet: String?
    let mood: MoodLevel?
}
