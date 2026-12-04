import Foundation

nonisolated extension YearInReviewAggregator {
    struct ReviewHabits {
        let data: YearInReviewHabitData?
        let scheduledDays: [HabitDay]
        let completedDays: [Date]
    }

    struct HabitDay {
        let date: Date
        let weekday: Weekday?
        let isWeekday: Bool
        var scheduled = 0
        var completed = 0

        var ratio: Double { scheduled > 0 ? Double(completed) / Double(scheduled) : 0 }
    }

    /// The archive day is excluded and the creation day included, as in the habit heatmap (§4.6).
    static func isHabitScheduled(_ habit: Habit, on day: Date, calendar: Calendar) -> Bool {
        day >= calendar.startOfDay(for: habit.createdAt)
            && (habit.archivedAt.map { day < calendar.startOfDay(for: $0) } ?? true)
            && habit.schedule.isActive(on: day, calendar: calendar)
    }

    static func habitStatistics(
        habits: [Habit], records: [HabitRecord], days: [Date], period: YearInReviewPeriod
    ) -> ReviewHabits {
        guard !habits.isEmpty else { return ReviewHabits(data: nil, scheduledDays: [], completedDays: []) }
        let calendar = period.calendar
        var completedByHabit: [UUID: Set<Date>] = [:]
        for record in records where record.isCompleted && period.contains(record.date) {
            completedByHabit[record.habitID, default: []].insert(calendar.startOfDay(for: record.date))
        }

        let usesWeekdays = habits.contains { $0.schedule == .weekdays }
        var daily = days.map { day in
            HabitDay(date: day, weekday: Weekday(rawValue: calendar.component(.weekday, from: day)),
                     isWeekday: usesWeekdays && !calendar.isDateInWeekend(day))
        }
        var candidates: [YearInReviewMVPHabit] = []
        for habit in habits {
            if _Concurrency.Task.isCancelled { break }
            let created = calendar.startOfDay(for: habit.createdAt)
            let archived = habit.archivedAt.map { calendar.startOfDay(for: $0) } ?? period.endExclusive
            let recorded = completedByHabit[habit.id] ?? []
            guard created < period.endExclusive, archived > period.start else { continue }
            let isActive: (HabitDay) -> Bool
            switch habit.schedule {
            case .daily:
                isActive = { _ in true }
            case .weekdays:
                isActive = { $0.isWeekday }
            case .custom(let weekdays):
                let activeWeekdays = Set(weekdays)
                isActive = { $0.weekday.map(activeWeekdays.contains) == true }
            }
            var streak = 0
            var best = 0
            var completions = 0
            var scheduled = 0
            for (index, day) in days.enumerated() where created <= day && day < archived {
                guard isActive(daily[index]) else { continue }
                scheduled += 1
                daily[index].scheduled += 1
                if recorded.contains(day) {
                    daily[index].completed += 1
                    completions += 1
                    streak += 1
                    best = max(best, streak)
                } else {
                    streak = 0
                }
            }
            guard completions > 0 else { continue }
            candidates.append(YearInReviewMVPHabit(
                habitID: habit.id, title: habit.title, iconName: habit.iconName, colorHex: habit.colorHex,
                longestStreak: best, totalCompletions: completions, completionRate: Double(completions) / Double(scheduled)
            ))
        }

        let scheduledDays = daily.filter { $0.scheduled > 0 }
        let completedDays = daily.compactMap { $0.completed > 0 ? $0.date : nil }
        guard !completedDays.isEmpty else { return ReviewHabits(data: nil, scheduledDays: scheduledDays, completedDays: []) }
        let weekdays = Dictionary(grouping: scheduledDays, by: \.weekday)
        let strongest = weekdays.compactMap { weekday, days -> YearInReviewWeekdayStat? in
            guard let weekday, let rate = average(days.lazy.map(\.ratio)) else { return nil }
            return YearInReviewWeekdayStat(weekday: weekday, completionRate: rate,
                                           completedCount: days.reduce(0) { $0 + $1.completed })
        }.sorted {
            if $0.completionRate != $1.completionRate { return $0.completionRate > $1.completionRate }
            if $0.completedCount != $1.completedCount { return $0.completedCount > $1.completedCount }
            return $0.weekday.rawValue < $1.weekday.rawValue
        }.first
        let mvp = candidates.sorted {
            if $0.longestStreak != $1.longestStreak { return $0.longestStreak > $1.longestStreak }
            if $0.totalCompletions != $1.totalCompletions { return $0.totalCompletions > $1.totalCompletions }
            if $0.title != $1.title { return $0.title < $1.title }
            return $0.habitID.uuidString < $1.habitID.uuidString
        }.first
        let data = YearInReviewHabitData(
            totalCompletions: candidates.reduce(0) { $0 + $1.totalCompletions }, mvpHabit: mvp,
            perfectDaysCount: scheduledDays.count { $0.completed == $0.scheduled },
            overallCompletionRate: average(scheduledDays.lazy.map(\.ratio)), strongestWeekday: strongest,
            grassDays: daily.map {
                YearInReviewGrassDay(date: $0.date, level: Int(ceil($0.ratio * 4)),
                                     completionRatio: $0.scheduled > 0 ? $0.ratio : nil)
            }
        )
        return ReviewHabits(data: data, scheduledDays: scheduledDays, completedDays: completedDays)
    }
}
