import Foundation

nonisolated struct YearInReviewSleepFitnessData: Equatable, Sendable {
    let recordedSleepDays: Int
    let totalSleepHours: Double
    let averageSleepHours: Double?
    let averageBedtimeMinutes: Int?
    let averageWakeTimeMinutes: Int?
    let chronotype: YearInReviewChronotype?
    let bestSleepDay: YearInReviewSleepHighlightDay?
    let latestBedtimeDay: YearInReviewLatestBedtimeDay?
    let allThreeRingsClosedDays: Int?
    let totalActiveEnergyKcal: Double?
    let totalExerciseMinutes: Double?
}

nonisolated enum YearInReviewChronotype: String, Equatable, Sendable {
    case earlyBird, balanced, nightOwl
}

nonisolated struct YearInReviewSleepHighlightDay: Equatable, Sendable {
    let date: Date
    let sleepHours: Double
    let deepSleepMinutes: Double?
}

nonisolated struct YearInReviewLatestBedtimeDay: Equatable, Sendable {
    let date: Date
    let bedtime: Date
}
