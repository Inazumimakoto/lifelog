import SwiftUI

struct YearInReviewScheduleSlideView: View {
    @Environment(\.reviewMotion) private var motion
    private struct CategoryRow: Identifiable {
        let id: String
        let displayName: String
        let eventCount: Int
        let barRatio: Double
        let color: Color
        let delay: TimeInterval
    }

    private let totalEvents: Int
    private let categoryRows: [CategoryRow]
    private let scheduledHoursText: String
    private let tasksText: String
    private let highPriorityText: String
    private let onTimeText: String?

    init(data: YearInReviewScheduleData) {
        totalEvents = data.totalEvents
        scheduledHoursText = YearInReviewL10n.duration(minutes: data.totalScheduledHours * 60)
        tasksText = data.completedTasksCount.formatted()
        highPriorityText = data.highPriorityCompletedCount.formatted()
        onTimeText = data.onTimeCompletionRate.map { YearInReviewL10n.percentage($0) }
        let maxCategoryCount = max(1, data.categoryBreakdown.map(\.eventCount).max() ?? 1)
        categoryRows = data.categoryBreakdown.enumerated().map { index, category in
            CategoryRow(id: category.id, displayName: CategoryPalette.displayName(for: category.categoryName),
                        eventCount: category.eventCount,
                        barRatio: Self.normalizedBarRatio(for: category.eventCount, maxCount: maxCategoryCount),
                        color: CategoryPalette.color(for: category.categoryName), delay: 2.65 + Double(index) * 0.48)
        }
    }

    nonisolated static func normalizedBarRatio(for count: Int, maxCount: Int) -> Double {
        guard maxCount > 0 else { return 0 }
        return Double(min(max(0, count), maxCount)) / Double(maxCount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            ReviewHeading(title: .schedule, symbol: "calendar.badge.checkmark")
            ReviewHero(value: YearInReviewL10n.number(motion.count(totalEvents, from: 0.2, duration: 1.05)), label: .events)
                .reviewBeat(from: 0.2)
            ReviewPanel {
                ReviewMetric(label: .scheduledHours, value: scheduledHoursText)
                ReviewMetric(label: .tasks, value: tasksText)
                ReviewMetric(label: .highPriority, value: highPriorityText)
                if let onTimeText { ReviewMetric(label: .onTime, value: onTimeText) }
            }
            .reviewBeat(from: 1.5)
            if !categoryRows.isEmpty {
                ReviewPanel {
                    Text(YearInReviewL10n.categories.text).font(.headline)
                    ForEach(categoryRows) { category in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(verbatim: category.displayName).lineLimit(1)
                                Spacer()
                                Text(verbatim: YearInReviewL10n.number(motion.count(category.eventCount, from: category.delay, duration: 0.62))).bold()
                            }.font(.subheadline)
                            YearInReviewAnimatedBar(targetRatio: category.barRatio, delay: category.delay, duration: 0.62,
                                                    color: category.color)
                        }
                        .accessibilityElement(children: .combine)
                        .reviewBeat(from: category.delay, offsetY: 7)
                    }
                }
                .reviewBeat(from: 2.5)
            }
        }
    }
}
