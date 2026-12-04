import Foundation

nonisolated extension YearInReviewAggregator {
    struct CompletedTask {
        let day: Date
        let priority: TaskPriority
        let onTime: Bool?
    }

    private struct EventTotals {
        var count = 0
        var hours: Double = 0

        mutating func add(hours: Double) {
            count += 1
            self.hours += hours
        }
    }

    static func scheduleStatistics(
        events: [CalendarEvent], tasks: [CompletedTask], diaries: [ReviewDiary],
        health: [HealthSummary], habits: ReviewHabits, period: YearInReviewPeriod, weekStart: CalendarWeekStart
    ) -> (data: YearInReviewScheduleData?, eventDays: Set<Date>) {
        guard !events.isEmpty || !tasks.isEmpty else { return (nil, []) }
        let calendar = weekStart.applying(to: period.calendar)
        var eventDays: Set<Date> = []
        var categoryTotals: [String: EventTotals] = [:]
        var weekTotals: [Date: EventTotals] = [:]
        var weeksByDay: [Date: DateInterval] = [:]
        var nextDays: [Date: Date] = [:]
        var allDayCount = 0
        var totalHours: Double = 0
        for event in events {
            if _Concurrency.Task.isCancelled { return (nil, []) }
            let start = max(period.start, event.displayStartDate(calendar: calendar))
            let end = min(period.endExclusive, event.displayEndDate(calendar: calendar))
            let startDay = calendar.startOfDay(for: start)
            let hours = event.isAllDay ? 0 : max(0, end.timeIntervalSince(start) / 3600)
            totalHours += hours
            if event.isAllDay { allDayCount += 1 }
            categoryTotals[event.calendarName, default: EventTotals()].add(hours: hours)

            var cursor = start
            var cursorDay = startDay
            // Count a spanning occurrence once in each week it touches.
            repeat {
                guard let week = weeksByDay[cursorDay] ?? calendar.dateInterval(of: .weekOfYear, for: cursor) else { break }
                weeksByDay[cursorDay] = week
                weeksByDay[week.start] = week
                let weekEnd = min(end, week.end)
                let weekHours = event.isAllDay ? 0 : max(0, weekEnd.timeIntervalSince(cursor) / 3600)
                weekTotals[week.start, default: EventTotals()].add(hours: weekHours)
                cursor = week.end
                cursorDay = cursor
            } while cursor < end

            var day = startDay
            repeat {
                eventDays.insert(day)
                guard let next = nextDays[day] ?? calendar.dateInterval(of: .day, for: day)?.end else { break }
                nextDays[day] = next
                day = next
            } while day < end
        }

        let categories = categoryTotals.map { name, counts in
            YearInReviewCategoryStat(categoryName: name, eventCount: counts.count,
                                     totalHours: counts.hours, shareRatio: Double(counts.count) / Double(events.count))
        }.sorted {
            if $0.eventCount != $1.eventCount { return $0.eventCount > $1.eventCount }
            if $0.totalHours != $1.totalHours { return $0.totalHours > $1.totalHours }
            return $0.categoryName < $1.categoryName
        }
        let busiest = weekTotals.max { lhs, rhs in
            if lhs.value.count != rhs.value.count { return lhs.value.count < rhs.value.count }
            if lhs.value.hours != rhs.value.hours { return lhs.value.hours < rhs.value.hours }
            return lhs.key < rhs.key
        }.flatMap { start, totals -> YearInReviewBusiestWeek? in
            guard let week = weeksByDay[start],
                  let lastDay = calendar.dateInterval(of: .day, for: week.end.addingTimeInterval(-1))?.start else { return nil }
            let window = start..<week.end
            return YearInReviewBusiestWeek(
                weekStart: start, weekEnd: lastDay, eventCount: totals.count, scheduledHours: totals.hours,
                completedTasksCount: tasks.count { window.contains($0.day) },
                averageSleepHours: average(health.lazy.filter { window.contains($0.date) }.compactMap(\.sleepHours)),
                averageMood: average(diaries.lazy.filter { window.contains($0.day) }.compactMap { $0.entry.mood.map { Double($0.rawValue) } }),
                habitCompletionRate: average(habits.scheduledDays.lazy.filter { window.contains($0.date) }.map(\.ratio))
            )
        }
        return (YearInReviewScheduleData(
            totalEvents: events.count, allDayEventsCount: allDayCount, totalScheduledHours: totalHours,
            categoryBreakdown: Array(categories.prefix(5)), completedTasksCount: tasks.count,
            highPriorityCompletedCount: tasks.count { $0.priority == .high },
            onTimeCompletionRate: average(tasks.lazy.compactMap { $0.onTime.map { $0 ? 1.0 : 0.0 } }),
            busiestWeek: busiest
        ), eventDays)
    }
}
