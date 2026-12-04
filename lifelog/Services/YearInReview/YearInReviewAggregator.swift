import Foundation

/// Aggregates value snapshots by Gregorian civil dates in the supplied time zone.
nonisolated enum YearInReviewAggregator {
    static func build(input: YearInReviewInput, liveHealthSummaries: [HealthSummary] = []) -> YearInReviewReport {
        let period = YearInReviewPeriod(year: input.year, referenceDate: input.referenceDate, calendar: input.calendar)
        func report(activeDays: Int = 0, slides: [YearInReviewSlide] = []) -> YearInReviewReport {
            YearInReviewReport(
                year: input.year, periodStart: period?.start ?? .distantPast,
                periodEnd: period?.end ?? .distantPast, periodEndExclusive: period?.endExclusive ?? .distantPast,
                isYearInProgress: period?.isYearInProgress ?? false, activeDaysCount: activeDays, slides: slides
            )
        }

        guard let period, !period.isFuture, !_Concurrency.Task.isCancelled else { return report() }
        let calendar = period.calendar
        let events = EventQuerying.resolved(
            internalEvents: input.localEvents, exceptions: input.calendarExceptions,
            externalEvents: input.externalEvents, rangeStart: period.start,
            rangeEndExclusive: period.endExclusive, calendar: calendar
        )
        guard !_Concurrency.Task.isCancelled else { return report() }
        let diaries = input.diaryEntries.compactMap { entry -> ReviewDiary? in
            let day = diaryDay(entry, calendar: calendar)
            return period.contains(day) ? ReviewDiary(entry: entry, day: day, calendar: calendar) : nil
        }.sorted(by: ReviewDiary.earlier)
        let healthDays = healthSummaries(in: period, stored: input.healthSummaries, live: liveHealthSummaries)
        let completedTasks = input.tasks.compactMap { task -> CompletedTask? in
            guard let date = completionDay(task, calendar: calendar), period.contains(date) else { return nil }
            return CompletedTask(day: date, priority: task.priority, onTime: isOnTime(task, completionDay: date, calendar: calendar))
        }

        let days = period.days
        let habits = habitStatistics(habits: input.habits, records: input.habitRecords, days: days, period: period)
        guard !_Concurrency.Task.isCancelled else { return report() }
        let schedule = scheduleStatistics(
            events: events, tasks: completedTasks, diaries: diaries, health: healthDays,
            habits: habits, period: period, weekStart: input.weekStart
        )
        let diary = diaryStatistics(diaries, tags: input.emotionTags, localizedNames: input.localizedEmotionTagNames, days: days)
        guard !_Concurrency.Task.isCancelled else { return report() }
        let mood = moodStatistics(diaries)
        let filmRoll = filmRollStatistics(diaries)
        let places = placeStatistics(diaries, definitions: input.locationVisitTagDefinitions, period: period)
        let steps = stepsStatistics(healthDays, diaries: diaries, locale: input.locale, isDiaryTextHidden: input.isDiaryTextHidden)
        let sleep = sleepFitnessStatistics(healthDays, period: period)
        let finale = finaleStatistics(letters: input.letters, sharedLetters: input.sharedLetters, anniversaries: input.anniversaries, period: period)

        var activeDays = schedule.eventDays
        activeDays.formUnion(completedTasks.lazy.map(\.day))
        activeDays.formUnion(habits.completedDays)
        activeDays.formUnion(diaries.lazy.map(\.day))
        activeDays.formUnion(healthDays.lazy.filter(healthHasSlideData).map(\.date))

        var slides: [YearInReviewSlide] = []
        if let data = schedule.data {
            slides.append(.scheduleAndTasks(data))
            if let week = data.busiestWeek { slides.append(.busiestWeek(week)) }
        }
        if let data = habits.data { slides.append(.habits(data)) }
        if let diary { slides.append(.diaryAndEmotions(diary)) }
        if let mood { slides.append(.moodWave(mood)) }
        if let data = filmRoll.data { slides.append(.photoFilmRoll(data)) }
        if let places { slides += [.footprintMap(places.footprint), .homePlaces(places.home)] }
        if let steps {
            slides.append(.stepsHighlight(steps))
            if let day = steps.mostWalkedDay { slides.append(.mostWalkedDay(day)) }
        }
        if let sleep { slides.append(.sleepAndFitness(sleep)) }
        guard !slides.isEmpty || finale.hasData else { return report(activeDays: activeDays.count) }
        guard !_Concurrency.Task.isCancelled else { return report() }

        let personality = personality(
            schedule: schedule.data, habits: habits.data, diary: diary, places: places,
            steps: steps, sleep: sleep, sharedLettersReceived: finale.received
        )
        let monthlyGrass = Dictionary(grouping: habits.data?.grassDays ?? []) { calendar.component(.month, from: $0.date) }
        let shareSummary = YearInReviewShareSummary(
            year: input.year, personality: personality, activeDaysCount: activeDays.count,
            totalEvents: events.count, completedTasksCount: completedTasks.count,
            totalSteps: steps?.totalSteps, distanceComparison: steps?.distanceComparison,
            diaryDaysCount: diary?.uniqueDaysWritten ?? 0, habitCompletionsCount: habits.data?.totalCompletions ?? 0,
            uniqueSpotsCount: places?.footprint.uniqueSpotCount ?? 0,
            miniGrassLevels: (1...12).map { month in monthlyGrass[month]?.lazy.map(\.level).max() ?? 0 },
            topPlaceName: places?.shareSafeTopPlaceName,
            representativePhotoPath: filmRoll.representative?.path,
            representativePhotoIsVideo: filmRoll.representative?.isVideo ?? false,
            topEmotionTags: diary?.topEmotionTags ?? [], photoCandidates: filmRoll.photoCandidates
        )
        let highlights: [YearInReviewCoverHighlight] = [
            .events(schedule.data?.totalEvents ?? 0),
            .tasks(schedule.data?.completedTasksCount ?? 0),
            .habits(habits.data?.totalCompletions ?? 0),
            .diaryDays(diary?.uniqueDaysWritten ?? 0),
            .photos(filmRoll.data?.totalMediaCount ?? 0),
            .spots(places?.footprint.uniqueSpotCount ?? 0),
            .steps(steps?.totalSteps ?? 0)
        ].filter { $0.count > 0 }
        slides.insert(.cover(YearInReviewCoverData(
            year: input.year, activeDaysCount: activeDays.count, periodStart: period.start,
            periodEnd: period.end, isYearInProgress: period.isYearInProgress, highlights: highlights
        )), at: 0)
        slides.append(.personality(personality))
        slides.append(.shareCard(shareSummary))
        let delivery = YearInReviewPeriod.defaultLetterDelivery(for: input.year, referenceDate: input.referenceDate, calendar: calendar)
        slides.append(.letterPrompt(YearInReviewLetterPromptData(
            year: input.year, nextYear: delivery.targetYear, letterDeliveryDate: delivery.deliveryDate,
            lettersWrittenCount: finale.written,
            lettersOpenedCount: finale.opened, sharedLettersReceivedCount: finale.received,
            anniversariesCelebrated: finale.anniversaries
        )))
        slides.append(.closing(YearInReviewClosingData(
            year: input.year, nextYear: delivery.targetYear, activeDaysCount: activeDays.count
        )))
        return report(activeDays: activeDays.count, slides: slides)
    }

    static func diaryDay(_ entry: DiaryEntry, calendar: Calendar) -> Date {
        calendar.startOfDay(for: DateOnlyProjection.project(
            entry.date, sourceTimeZoneIdentifier: entry.dateOnlyTimeZoneIdentifier, calendar: calendar
        ))
    }

    static func completionDay(_ task: Task, calendar: Calendar) -> Date? {
        guard task.isCompleted else { return nil }
        let date = task.completedAt ?? projectedDueDate(task.endDate ?? task.startDate, task: task, calendar: calendar)
        return date.map { calendar.startOfDay(for: $0) }
    }

    private static func isOnTime(_ task: Task, completionDay: Date, calendar: Calendar) -> Bool? {
        guard task.completedAt != nil,
              let due = projectedDueDate(task.endDate, task: task, calendar: calendar) else { return nil }
        return completionDay <= calendar.startOfDay(for: due)
    }

    private static func projectedDueDate(_ date: Date?, task: Task, calendar: Calendar) -> Date? {
        DateOnlyProjection.project(date, sourceTimeZoneIdentifier: task.dateOnlyTimeZoneIdentifier, calendar: calendar)
    }

    static func average(_ values: some Sequence<Double>) -> Double? {
        var total = 0.0
        var count = 0
        for value in values {
            total += value
            count += 1
        }
        return count == 0 ? nil : total / Double(count)
    }
}
