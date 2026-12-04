import Foundation

nonisolated extension YearInReviewAggregator {
    /// Checks persisted and cached records using the same criteria as the story.
    static func availableYears(from input: YearInReviewYearsInput) -> [Int] {
        let calendar = YearInReviewPeriod.civilCalendar(from: input.calendar)
        let currentYear = calendar.component(.year, from: input.referenceDate)
        let endExclusive = calendar.dateInterval(of: .day, for: input.referenceDate)?.end ?? input.referenceDate
        var years: Set<Int> = []

        func include(_ date: Date) {
            if date < endExclusive { years.insert(calendar.component(.year, from: date)) }
        }

        for diary in input.diaryEntries { include(diaryDay(diary, calendar: calendar)) }
        for task in input.tasks {
            if let date = completionDay(task, calendar: calendar) { include(date) }
        }
        for summary in input.healthSummaries where healthHasSlideData(summary) { include(summary.date) }
        let habits = Dictionary(input.habits.lazy.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for record in input.habitRecords where record.isCompleted {
            let day = calendar.startOfDay(for: record.date)
            if let habit = habits[record.habitID], isHabitScheduled(habit, on: day, calendar: calendar) { include(day) }
        }
        for letter in input.letters {
            if letter.status != .draft { include(letter.createdAt) }
            if let opened = letter.openedAt { include(opened) }
        }
        for letter in input.sharedLetters {
            include(letter.deliveredAt)
            include(letter.openedAt)
        }

        for anniversary in input.anniversaries {
            let date = DateOnlyProjection.project(
                anniversary.targetDate, sourceTimeZoneIdentifier: anniversary.dateOnlyTimeZoneIdentifier, calendar: calendar
            )
            let firstYear = calendar.component(.year, from: date)
            guard firstYear <= currentYear else { continue }
            let lastYear = anniversary.repeatsYearly ? currentYear : firstYear
            for year in firstYear...lastYear where !years.contains(year) {
                if let period = YearInReviewPeriod(year: year, referenceDate: input.referenceDate, calendar: calendar),
                   anniversaryHighlight(anniversary, period: period) != nil {
                    years.insert(year)
                }
            }
        }

        // Resolve only calendar candidate years not already known to contain data.
        // A series can skip whole years or be fully cancelled in a candidate year.
        var eventYears: Set<Int> = []
        func addEventYears(_ event: CalendarEvent, expand: Bool) {
            let start = event.displayStartDate(calendar: calendar)
            var end = event.displayEndDate(calendar: calendar)
            if expand, let rule = event.recurrenceRule, event.occurrenceReference == nil {
                // Include time-zone projection and duration of the last occurrence.
                end = rule.until.map { $0.addingTimeInterval(max(0, end.timeIntervalSince(start)) + 172_800) } ?? endExclusive
            }
            guard start < endExclusive else { return }
            let firstYear = calendar.component(.year, from: start)
            let lastDay = max(start, end.addingTimeInterval(-0.001))
            let lastYear = min(currentYear, calendar.component(.year, from: lastDay))
            if firstYear <= lastYear { eventYears.formUnion(firstYear...lastYear) }
        }
        for event in input.localEvents { addEventYears(event, expand: true) }
        for event in input.externalEvents { addEventYears(event, expand: false) }
        for exception in input.calendarExceptions {
            if let replacement = exception.replacement { addEventYears(replacement, expand: false) }
        }
        for year in eventYears.subtracting(years) {
            guard let period = YearInReviewPeriod(year: year, referenceDate: input.referenceDate, calendar: calendar) else { continue }
            let events = EventQuerying.resolved(
                internalEvents: input.localEvents, exceptions: input.calendarExceptions, externalEvents: input.externalEvents,
                rangeStart: period.start, rangeEndExclusive: period.endExclusive, calendar: calendar
            )
            if !events.isEmpty { years.insert(year) }
        }
        return years.filter { $0 <= currentYear }.sorted(by: >)
    }

    static func hasData(for year: Int, from input: YearInReviewYearsInput) -> Bool {
        guard let period = YearInReviewPeriod(year: year, referenceDate: input.referenceDate, calendar: input.calendar) else { return false }
        return hasData(in: period, from: input)
    }

    static func hasData(in period: YearInReviewPeriod, from input: YearInReviewYearsInput) -> Bool {
        guard !period.isFuture, !_Concurrency.Task.isCancelled else { return false }
        let calendar = period.calendar

        if input.diaryEntries.contains(where: { period.contains(diaryDay($0, calendar: calendar)) }) { return true }
        if input.tasks.contains(where: { completionDay($0, calendar: calendar).map(period.contains) == true }) { return true }
        if input.healthSummaries.contains(where: { period.contains($0.date) && healthHasSlideData($0) }) { return true }

        if !input.habitRecords.isEmpty {
            let habits = Dictionary(input.habits.lazy.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            if input.habitRecords.contains(where: { record in
                guard record.isCompleted, let habit = habits[record.habitID] else { return false }
                let day = calendar.startOfDay(for: record.date)
                return period.contains(day) && isHabitScheduled(habit, on: day, calendar: calendar)
            }) { return true }
        }

        if input.letters.contains(where: {
            ($0.status != .draft && period.contains($0.createdAt)) || $0.openedAt.map(period.contains) == true
        }) { return true }
        if input.sharedLetters.contains(where: { period.contains($0.deliveredAt) || period.contains($0.openedAt) }) { return true }
        if input.anniversaries.contains(where: { anniversaryHighlight($0, period: period) != nil }) { return true }
        if input.externalEvents.contains(where: {
            EventQuerying.overlaps($0, rangeStart: period.start, rangeEndExclusive: period.endExclusive, calendar: calendar)
        }) { return true }

        guard !_Concurrency.Task.isCancelled else { return false }
        return !EventQuerying.resolved(
            internalEvents: input.localEvents, exceptions: input.calendarExceptions, externalEvents: [],
            rangeStart: period.start, rangeEndExclusive: period.endExclusive, calendar: calendar
        ).isEmpty
    }
}
