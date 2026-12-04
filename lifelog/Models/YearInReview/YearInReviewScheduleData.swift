import Foundation

nonisolated struct YearInReviewScheduleData: Equatable, Sendable {
    let totalEvents: Int
    let allDayEventsCount: Int
    let totalScheduledHours: Double
    let categoryBreakdown: [YearInReviewCategoryStat]
    let completedTasksCount: Int
    let highPriorityCompletedCount: Int
    let onTimeCompletionRate: Double?
    let busiestWeek: YearInReviewBusiestWeek?
}

nonisolated struct YearInReviewCategoryStat: Equatable, Sendable, Identifiable {
    let categoryName: String
    let eventCount: Int
    let totalHours: Double
    /// This category's fraction of all events, including all-day events.
    let shareRatio: Double

    var id: String { categoryName }
}

nonisolated struct YearInReviewBusiestWeek: Equatable, Sendable {
    let weekStart: Date
    /// Start of the last civil day in the week, inclusive for display.
    let weekEnd: Date
    let eventCount: Int
    let scheduledHours: Double
    let completedTasksCount: Int
    let averageSleepHours: Double?
    let averageMood: Double?
    let habitCompletionRate: Double?
}
