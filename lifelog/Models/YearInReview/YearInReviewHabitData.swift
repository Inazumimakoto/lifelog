import Foundation

nonisolated struct YearInReviewHabitData: Equatable, Sendable {
    let totalCompletions: Int
    let mvpHabit: YearInReviewMVPHabit?
    let perfectDaysCount: Int
    let overallCompletionRate: Double?
    let strongestWeekday: YearInReviewWeekdayStat?
    let grassDays: [YearInReviewGrassDay]
}

nonisolated struct YearInReviewMVPHabit: Equatable, Sendable, Identifiable {
    let habitID: UUID
    let title: String
    let iconName: String
    let colorHex: String
    let longestStreak: Int
    let totalCompletions: Int
    let completionRate: Double?

    var id: UUID { habitID }
}

nonisolated struct YearInReviewWeekdayStat: Equatable, Sendable, Identifiable {
    let weekday: Weekday
    let completionRate: Double
    let completedCount: Int

    var id: Weekday { weekday }
}

nonisolated struct YearInReviewGrassDay: Equatable, Sendable, Identifiable {
    let date: Date
    let level: Int
    /// A scheduled day with no completions has rate zero. Unscheduled days have no rate.
    let completionRatio: Double?

    var id: Date { date }
}
