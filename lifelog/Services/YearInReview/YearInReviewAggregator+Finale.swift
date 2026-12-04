import Foundation

nonisolated extension YearInReviewAggregator {
    struct ReviewFinale {
        let written: Int
        let opened: Int
        let received: Int
        let anniversaries: [YearInReviewAnniversaryHighlight]

        var hasData: Bool { written > 0 || opened > 0 || received > 0 || !anniversaries.isEmpty }
    }

    static func finaleStatistics(
        letters: [Letter], sharedLetters: [SharedLetter], anniversaries: [Anniversary], period: YearInReviewPeriod
    ) -> ReviewFinale {
        let highlights = anniversaries.compactMap { anniversaryHighlight($0, period: period) }.sorted {
            if $0.date != $1.date { return $0.date > $1.date }
            if $0.title != $1.title { return $0.title < $1.title }
            return $0.id.uuidString < $1.id.uuidString
        }
        return ReviewFinale(
            written: letters.count { $0.status != .draft && period.contains($0.createdAt) },
            opened: letters.count { $0.openedAt.map(period.contains) ?? false }
                + sharedLetters.count { period.contains($0.openedAt) },
            received: sharedLetters.count { period.contains($0.deliveredAt) },
            anniversaries: Array(highlights.prefix(3))
        )
    }

    static func anniversaryHighlight(_ anniversary: Anniversary, period: YearInReviewPeriod) -> YearInReviewAnniversaryHighlight? {
        let calendar = period.calendar
        let base = calendar.startOfDay(for: DateOnlyProjection.project(
            anniversary.targetDate, sourceTimeZoneIdentifier: anniversary.dateOnlyTimeZoneIdentifier, calendar: calendar
        ))
        var occurrence = base
        var elapsed: Int?
        if anniversary.repeatsYearly {
            let match = calendar.dateComponents([.month, .day], from: base)
            guard let next = calendar.nextDate(
                after: period.start.addingTimeInterval(-1), matching: match,
                matchingPolicy: .nextTimePreservingSmallerComponents
            ), base <= next else { return nil }
            occurrence = calendar.startOfDay(for: next)
            elapsed = calendar.component(.year, from: occurrence) - calendar.component(.year, from: base)
        }
        guard period.contains(occurrence) else { return nil }
        return YearInReviewAnniversaryHighlight(id: anniversary.id, title: anniversary.title, date: occurrence, yearsElapsed: elapsed)
    }

    static func personality(
        schedule: YearInReviewScheduleData?, habits: YearInReviewHabitData?, diary: YearInReviewDiaryData?,
        places: ReviewPlaces?, steps: YearInReviewStepsData?, sleep: YearInReviewSleepFitnessData?,
        sharedLettersReceived: Int = 0
    ) -> YearInReviewPersonality {
        struct Candidate {
            let kind: YearInReviewPersonalityKind
            let score: Double
            let evidence: [YearInReviewPersonalityEvidence]
        }
        /// Hyperbolic saturation keeps every metric strictly in 0..<1 so one high-volume
        /// source (e.g. hundreds of places or everyday step totals) cannot crowd out others.
        func saturate(_ value: Double, halfPoint: Double) -> Double {
            guard value > 0, halfPoint > 0 else { return 0 }
            return value / (value + halfPoint)
        }
        /// Combines two normalized 0...1 signals on the same 0...1 scale as single-signal types:
        /// the stronger signal leads and the secondary signal contributes a bounded boost.
        func combine(_ a: Double, _ b: Double, secondaryWeight: Double = 0.35) -> Double {
            let primary = max(a, b)
            let secondary = min(a, b)
            return primary + (1 - primary) * secondaryWeight * secondary
        }

        let spots = places?.footprint.uniqueSpotCount ?? 0
        let totalSteps = steps?.totalSteps ?? 0
        let events = schedule?.totalEvents ?? 0
        let tasks = schedule?.completedTasksCount ?? 0
        let habitStreak = habits?.mvpHabit?.longestStreak ?? 0
        let perfectDays = habits?.perfectDaysCount ?? 0
        let diaryDays = diary?.uniqueDaysWritten ?? 0
        let diaryCharacters = diary?.totalCharacters ?? 0
        let sleepDays = sleep?.recordedSleepDays ?? 0
        let bedtime = sleep?.averageBedtimeMinutes
        let wake = sleep?.averageWakeTimeMinutes
        let socialTags: Set<String> = ["友人", "家族", "デート", "friends", "family", "date"]
        let matchingSocialTags = (places?.home.topVisitTags ?? []).filter {
            socialTags.contains(DiaryVisitTagNormalizer.key(for: $0.name))
        }
        let socialTag = matchingSocialTags.first
        let socialCount = matchingSocialTags.reduce(0) { $0 + $1.count }
        let earlyWake = wake.flatMap { (240..<390).contains($0) ? $0 : nil }
        let lateBedtime = bedtime.flatMap { (30..<360).contains($0) ? $0 : nil }

        let explorerEvidence: [YearInReviewPersonalityEvidence] = [
            spots > 0 ? .uniqueSpots(spots) : nil, totalSteps > 0 ? .totalSteps(totalSteps) : nil
        ].compactMap { $0 }
        let habitEvidence: [YearInReviewPersonalityEvidence] = [
            habitStreak > 0 ? .habitStreak(habitStreak) : nil, perfectDays > 0 ? .perfectHabitDays(perfectDays) : nil
        ].compactMap { $0 }
        let scheduleEvidence: [YearInReviewPersonalityEvidence] = [
            tasks > 0 ? .tasksCompleted(tasks) : nil, events > 0 ? .eventsCompleted(events) : nil
        ].compactMap { $0 }
        let diaryEvidence: [YearInReviewPersonalityEvidence] = diaryDays > 0 ? [.diaryDays(diaryDays)] : []

        let explorerScore = combine(
            saturate(Double(spots), halfPoint: 45),
            saturate(Double(totalSteps), halfPoint: 3_500_000)
        )
        let habitScore = combine(
            saturate(Double(habitStreak), halfPoint: 25),
            saturate(Double(perfectDays), halfPoint: 45)
        )
        let scheduleScore = combine(
            saturate(Double(tasks), halfPoint: 65),
            saturate(Double(events), halfPoint: 160)
        )
        let diaryScore = combine(
            saturate(Double(diaryDays), halfPoint: 55),
            saturate(Double(diaryCharacters), halfPoint: 18_000)
        )
        let nightScore: Double = {
            guard lateBedtime != nil else { return 0 }
            let rhythm = saturate(Double(sleepDays), halfPoint: 35)
            let output = max(saturate(Double(diaryDays), halfPoint: 40), saturate(Double(tasks), halfPoint: 60))
            let boost = sleepDays >= 14 ? 0.06 : 0
            return min(0.96, combine(rhythm, output) + boost)
        }()
        let morningScore: Double = {
            guard earlyWake != nil else { return 0 }
            let rhythm = saturate(Double(sleepDays), halfPoint: 35)
            let activity = max(saturate(Double(totalSteps), halfPoint: 2_500_000), saturate(Double(habitStreak), halfPoint: 25))
            let boost = sleepDays >= 14 ? 0.06 : 0
            return min(0.96, combine(rhythm, activity) + boost)
        }()
        let socialScore = combine(
            saturate(Double(socialCount), halfPoint: 14),
            saturate(Double(sharedLettersReceived), halfPoint: 3)
        )

        let balancedPillars: [(score: Double, evidence: YearInReviewPersonalityEvidence?)] = [
            (scheduleScore, scheduleEvidence.first),
            (habitScore, habitEvidence.first),
            (diaryScore, diaryEvidence.first),
            (explorerScore, explorerEvidence.first)
        ]
        let balancedEvidence = Array(
            balancedPillars
                .sorted { $0.score > $1.score }
                .compactMap(\.evidence)
                .prefix(3)
        )

        // Declaration order breaks equal scores.
        let candidates = [
            Candidate(kind: .taskCrusher, score: scheduleScore, evidence: scheduleEvidence),
            Candidate(kind: .habitMaster, score: habitScore, evidence: habitEvidence),
            Candidate(kind: .storyteller, score: diaryScore, evidence: diaryEvidence),
            Candidate(kind: .socialConnector, score: socialScore,
                      evidence: socialTag.map { [.visitTagTop(name: $0.name, count: $0.count)] } ?? []),
            Candidate(kind: .nightCreator, score: nightScore,
                      evidence: lateBedtime.map { [.lateBedtime(minutes: $0)] + diaryEvidence } ?? []),
            Candidate(kind: .morningSprinter, score: morningScore,
                      evidence: earlyWake.map { [.earlyWake(minutes: $0)] + explorerEvidence } ?? []),
            Candidate(kind: .explorer, score: explorerScore, evidence: explorerEvidence)
        ]
        let ranked = candidates.sorted { lhs, rhs in lhs.score > rhs.score }
        let top = ranked[0]
        let secondScore = ranked.count > 1 ? ranked[1].score : 0

        // Award Balanced All-Rounder both for sparse starts and for genuinely well-rounded
        // years where at least 3 core pillars are active without a single runaway winner.
        let activeCorePillars = balancedPillars.count { $0.score >= 0.35 }
        let isWellRounded = activeCorePillars >= 3 && top.score < 0.85 && (top.score - secondScore) <= 0.08
        if top.score < 0.18 || isWellRounded {
            return YearInReviewPersonality(
                kind: .balancedAllRounder,
                symbolName: YearInReviewPersonalityKind.balancedAllRounder.symbolName,
                evidence: balancedEvidence
            )
        }
        return YearInReviewPersonality(
            kind: top.kind,
            symbolName: top.kind.symbolName,
            evidence: Array(top.evidence.prefix(3))
        )
    }
}
