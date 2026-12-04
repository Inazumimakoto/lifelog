import Foundation

nonisolated extension YearInReviewAggregator {
    static func healthSummaries(in period: YearInReviewPeriod, stored: [HealthSummary], live: [HealthSummary]) -> [HealthSummary] {
        func normalizedDay(_ summary: HealthSummary) -> HealthSummary? {
            guard period.contains(summary.date) else { return nil }
            var value = summary
            value.date = period.calendar.startOfDay(for: summary.date)
            return value
        }
        let normalized = stored.compactMap(normalizedDay)
        let incoming = live.filter { period.contains($0.date) }
        let combined = HealthSummaryMerging.merge(existing: [], incoming: normalized + incoming)
        // HealthKit already returns civil day boundaries. Keep the previous
        // merge order when a caller supplies a timestamp within a day.
        guard incoming.contains(where: { $0.date != period.calendar.startOfDay(for: $0.date) }) else { return combined }
        return HealthSummaryMerging.merge(existing: [], incoming: combined.compactMap(normalizedDay))
    }

    static func stepsStatistics(
        _ health: [HealthSummary], diaries: [ReviewDiary], locale: Locale, isDiaryTextHidden: Bool
    ) -> YearInReviewStepsData? {
        let recorded = health.compactMap { summary in summary.steps.map { (date: summary.date, steps: max(0, $0)) } }
        let total = recorded.reduce(0) { $0 + $1.steps }
        guard total > 0 else { return nil }
        let distance = Double(total) * 0.00072
        let mostWalked = recorded.max {
            $0.steps == $1.steps ? $0.date < $1.date : $0.steps < $1.steps
        }.map { record in
            let entries = diaries.filter { $0.day == record.date }
            let representative = entries.max {
                let a = ($0.photoCount, $0.media.count, $0.characterCount)
                let b = ($1.photoCount, $1.media.count, $1.characterCount)
                return a == b ? ReviewDiary.earlier($0, $1) : a < b
            }
            let media = representative?.preferredMedia
            let diaryText = representative.flatMap { $0.trimmedText.isEmpty ? nil : $0.trimmedText }
                ?? entries.last { !$0.trimmedText.isEmpty }?.trimmedText
            return YearInReviewMostWalkedDay(
                date: record.date, steps: record.steps, photoPath: media?.path, isVideo: media?.isVideo ?? false,
                locationNames: locationNames(in: entries),
                diarySnippet: isDiaryTextHidden ? nil : diaryText.flatMap(snippet),
                mood: representative?.entry.mood ?? entries.last { $0.entry.mood != nil }?.entry.mood
            )
        }
        return YearInReviewStepsData(
            totalSteps: total, recordedDays: recorded.count,
            averageDailySteps: Int((Double(total) / Double(recorded.count)).rounded()),
            estimatedDistanceKm: distance, distanceComparison: distanceComparison(distance, locale: locale),
            mostWalkedDay: mostWalked
        )
    }

    static func distanceComparison(_ kilometers: Double, locale: Locale) -> YearInReviewDistanceComparison {
        if locale.language.languageCode?.identifier == "ja" {
            switch kilometers {
            case ..<200: return .yamanoteLoops(count: kilometers / 34.5)
            case ..<2000: return .tokyoOsakaTrips(count: kilometers / 500)
            default: return .japanLengthPercent(percent: kilometers / 3000 * 100)
            }
        }
        let marathons = kilometers / 42.195
        return kilometers < 1000
            ? .fullMarathons(count: marathons)
            : .earthCircumferencePercent(percent: kilometers / 40_075 * 100, marathons: marathons)
    }

    private static func snippet(_ text: String) -> String? {
        let collapsed = text.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        guard !collapsed.isEmpty else { return nil }
        guard collapsed.count > 120 else { return collapsed }
        return collapsed.prefix(119).trimmingCharacters(in: .whitespaces) + "…"
    }

    static func sleepFitnessStatistics(_ health: [HealthSummary], period: YearInReviewPeriod) -> YearInReviewSleepFitnessData? {
        let calendar = period.calendar
        let sleep = health.compactMap { summary -> YearInReviewSleepHighlightDay? in
            guard let hours = summary.sleepHours, hours > 0 else { return nil }
            var deepMinutes: Double?
            for stage in summary.sleepStages where stage.end > stage.start {
                switch stage.stage {
                case .deep: deepMinutes = (deepMinutes ?? 0) + stage.durationMinutes
                case .core, .rem: deepMinutes = deepMinutes ?? 0
                case .awake, .unspecified: break
                }
            }
            return YearInReviewSleepHighlightDay(date: summary.date, sleepHours: hours, deepSleepMinutes: deepMinutes)
        }
        let evaluatedRingDays = health.filter(hasEvaluatedRingGoals)
        let closedRings = evaluatedRingDays.isEmpty ? nil : evaluatedRingDays.count(where: ringsClosed)
        let energy = positiveTotal(health.lazy.compactMap(\.activeEnergy))
        let exercise = positiveTotal(health.lazy.compactMap(\.exerciseMinutes))
        guard !sleep.isEmpty || (closedRings ?? 0) > 0 || energy != nil || exercise != nil else { return nil }

        let bedtimes = health.compactMap { summary in
            summary.sleepStart.map { (date: summary.date, start: $0, minute: minutesOfDay($0, calendar: calendar)) }
        }
        let bedtime = circularMean(bedtimes.lazy.map(\.minute))
        let wakeTime = circularMean(health.lazy.compactMap { $0.sleepEnd.map { minutesOfDay($0, calendar: calendar) } })
        let bestSleep = sleep.max {
            let lhs = ($0.deepSleepMinutes ?? -1, $0.sleepHours, $0.date)
            let rhs = ($1.deepSleepMinutes ?? -1, $1.sleepHours, $1.date)
            return lhs < rhs
        }
        let latestBedtime = bedtimes.lazy.compactMap { entry -> (offset: Int, highlight: YearInReviewLatestBedtimeDay)? in
            guard period.contains(entry.start) else { return nil }
            let offset = (entry.minute - 18 * 60 + 1440) % 1440
            guard offset < 14 * 60 else { return nil }
            return (offset, YearInReviewLatestBedtimeDay(date: entry.date, bedtime: entry.start))
        }.max {
            $0.offset == $1.offset ? $0.highlight.date < $1.highlight.date : $0.offset < $1.offset
        }?.highlight
        return YearInReviewSleepFitnessData(
            recordedSleepDays: sleep.count, totalSleepHours: sleep.reduce(0) { $0 + $1.sleepHours },
            averageSleepHours: average(sleep.lazy.map(\.sleepHours)), averageBedtimeMinutes: bedtime,
            averageWakeTimeMinutes: wakeTime, chronotype: chronotype(bedtime: bedtime, wakeTime: wakeTime),
            bestSleepDay: bestSleep, latestBedtimeDay: latestBedtime, allThreeRingsClosedDays: closedRings,
            totalActiveEnergyKcal: energy, totalExerciseMinutes: exercise
        )
    }

    static func healthHasSlideData(_ summary: HealthSummary) -> Bool {
        (summary.steps ?? 0) > 0 || (summary.sleepHours ?? 0) > 0
            || (summary.activeEnergy ?? 0) > 0 || (summary.exerciseMinutes ?? 0) > 0 || ringsClosed(summary)
    }

    static func hasEvaluatedRingGoals(_ summary: HealthSummary) -> Bool {
        let moveGoal = summary.fitnessMoveMode == .time ? summary.moveMinutesGoal : summary.activeEnergyGoal
        return (moveGoal ?? 0) > 0 && (summary.exerciseMinutesGoal ?? 0) > 0 && (summary.standHoursGoal ?? 0) > 0
    }

    private static func positiveTotal(_ values: some Sequence<Double>) -> Double? {
        let total = values.lazy.filter { $0 > 0 }.reduce(0, +)
        return total > 0 ? total : nil
    }

    /// Ring goals are daily measurements (§4.8).
    private static func ringsClosed(_ summary: HealthSummary) -> Bool {
        func achieved(_ value: Double?, _ goal: Double?) -> Bool {
            guard let value, let goal, goal > 0 else { return false }
            return value >= goal
        }
        let moveClosed = summary.fitnessMoveMode == .time
            ? achieved(summary.moveMinutes, summary.moveMinutesGoal)
            : achieved(summary.activeEnergy, summary.activeEnergyGoal)
        return moveClosed && achieved(summary.exerciseMinutes, summary.exerciseMinutesGoal)
            && achieved(summary.standHours, summary.standHoursGoal)
    }

    private static func minutesOfDay(_ date: Date, calendar: Calendar) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }

    private static func circularMean(_ minutes: some Sequence<Int>) -> Int? {
        let radiansPerMinute = 2 * Double.pi / 1440
        var sumX = 0.0
        var sumY = 0.0
        var count = 0
        for minute in minutes {
            let angle = Double(minute) * radiansPerMinute
            sumX += cos(angle)
            sumY += sin(angle)
            count += 1
        }
        guard count > 0 else { return nil }
        let x = sumX / Double(count)
        let y = sumY / Double(count)
        guard hypot(x, y) > 1e-10 else { return nil }
        let minute = Int((atan2(y, x) / radiansPerMinute).rounded())
        return (minute + 1440) % 1440
    }

    private static func chronotype(bedtime: Int?, wakeTime: Int?) -> YearInReviewChronotype? {
        guard bedtime != nil || wakeTime != nil else { return nil }
        if (1080..<1350).contains(bedtime ?? -1) || (240..<390).contains(wakeTime ?? -1) { return .earlyBird }
        if (30..<360).contains(bedtime ?? -1) || (wakeTime ?? 0) >= 540 { return .nightOwl }
        return .balanced
    }
}
