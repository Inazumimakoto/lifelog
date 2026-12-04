import CoreLocation
import Foundation
import XCTest
@testable import lifelify

final class YearInReviewAggregatorTests: XCTestCase {
    func testFullYearAggregation_largeFixtureCompletesWithinOneSecond() throws {
        var input = fixture()
        let period = try XCTUnwrap(YearInReviewPeriod(year: input.year, referenceDate: input.referenceDate, calendar: calendar))
        let days = period.days
        XCTAssertEqual(days.count, 365)
        input.emotionTags = (0..<15).map { EmotionTag(emoji: "☀️", name: "気持ち\($0)", moodRange: 1...5) }
        let paragraph = String(repeating: "公園を散歩して、帰りに新しいお店に寄った。", count: 10)
        input.diaryEntries = days.enumerated().map { index, day in
            let tags = input.emotionTags[index % 15].hashTag + " " + input.emotionTags[(index + 1) % 15].hashTag
            let locations = stride(from: index, to: 1000, by: days.count).map { spot in
                DiaryLocation(name: "通り \(spot)", address: "東京 通り \(spot)", latitude: 30 + Double(spot) / 100,
                              longitude: 139, mapItemURL: nil, visitTags: ["散歩"])
            }
            return diary(day, paragraph + "\n" + tags, mood: .high, condition: 4,
                         locations: locations, photos: ["day-\(index).jpg"])
        }
        input.localEvents = (0..<500).map { index in
            let start = days[index % days.count].addingTimeInterval(9 * 3600)
            return event("Event \(index)", start, start.addingTimeInterval(3600))
        }
        input.habits = (0..<10).map { index in
            makeHabit("Habit \(index)", schedule: .custom(days: [.monday, .wednesday, .friday]), created: period.start)
        }
        input.habitRecords = input.habits.flatMap { habit in days.map { completion(habit, $0) } }
        input.healthSummaries = days.map { day in
            var summary = fitnessDay(day)
            summary.steps = 8000
            summary.sleepHours = 7.5
            summary.sleepStart = day.addingTimeInterval(-3600)
            summary.sleepEnd = day.addingTimeInterval(6.5 * 3600)
            return summary
        }

        let expected = YearInReviewAggregator.build(input: input)
        let footprint = try XCTUnwrap(footprintData(expected))
        XCTAssertEqual(footprint.uniqueSpotCount, 1000)
        XCTAssertEqual(footprint.monthlyCumulativeCounts, (1...12).map { month in
            footprint.monthlyPins.count { $0.firstVisitMonth <= month }
        })
        XCTAssertEqual(stepsData(expected)?.totalSteps, 2_920_000)
        guard case let .cover(cover)? = expected.slides.first else { return XCTFail("Missing cover") }
        XCTAssertEqual(cover.highlights, [.events(500), .habits(1560), .diaryDays(365), .photos(365), .spots(1000), .steps(2_920_000)])

        let clock = ContinuousClock()
        let durations = (0..<5).map { _ in
            let start = clock.now
            let report = YearInReviewAggregator.build(input: input)
            let duration = start.duration(to: clock.now)
            XCTAssertEqual(report, expected)
            return duration
        }.sorted()
        print("Year in Review full-year aggregation durations: \(durations)")
        XCTAssertLessThan(durations[2], .seconds(1))
    }

    func testCompiledDiaryHashtags_matchExistingUnicodeBoundariesAndLiteralNames() throws {
        let tag = "#楽しい"
        let expression = try XCTUnwrap(DiaryEmotionHashtag.compiledExpression(for: tag))
        let cases = [
            ("#楽しい", true), ("前 #楽しい 後", true), ("前\t#楽しい\t後", true),
            ("前\n#楽しい\r\n後", true), ("前\u{3000}#楽しい\u{3000}後", true),
            ("前\u{00A0}#楽しい\u{00A0}後", true), ("前\u{FEFF}#楽しい\u{FEFF}後", true),
            ("#楽しい日", false), ("前#楽しい", false), ("#楽しい。", false),
            ("前\u{200B}#楽しい", false), ("前\u{0085}#楽しい 後", false)
        ]
        for (text, expected) in cases {
            XCTAssertEqual(DiaryEmotionHashtag.contains(expression, in: text), expected, text.debugDescription)
            XCTAssertEqual(DiaryEmotionHashtag.contains(expression, in: text), DiaryEmotionHashtag.contains(tag, in: text))
        }

        let customTag = "#a+b (day)"
        let customExpression = try XCTUnwrap(DiaryEmotionHashtag.compiledExpression(for: customTag))
        XCTAssertTrue(DiaryEmotionHashtag.contains(customExpression, in: "前 \(customTag) 後"))
        XCTAssertFalse(DiaryEmotionHashtag.contains(customExpression, in: "前 #ab day 後"))
    }

    func testHealthSummaries_preserveStoredIdentityAndLegacyTimestampPrecedence() throws {
        let period = try XCTUnwrap(YearInReviewPeriod(year: 2026, referenceDate: date(2026, 12, 31), calendar: calendar))
        let day = date(2026, 3, 1)
        var stored = HealthSummary(date: day.addingTimeInterval(60))
        stored.steps = 500
        stored.weatherCondition = "Cloudy"
        var duplicate = HealthSummary(date: day)
        duplicate.steps = 700
        duplicate.sleepHours = 7.5
        var nextDay = HealthSummary(date: date(2027, 1, 1))
        nextDay.steps = 1

        var live = HealthSummary(date: day)
        live.steps = 900
        let refreshed = YearInReviewAggregator.healthSummaries(in: period, stored: [stored, duplicate], live: [live, nextDay])
        var expected = stored
        expected.date = day
        expected.steps = 900
        expected.sleepHours = 7.5
        XCTAssertEqual(refreshed, [expected])

        live.date = day.addingTimeInterval(3600)
        let legacy = YearInReviewAggregator.healthSummaries(in: period, stored: [stored, duplicate], live: [live])
        expected = live
        expected.date = day
        expected.steps = 700
        expected.sleepHours = 7.5
        expected.weatherCondition = "Cloudy"
        XCTAssertEqual(legacy, [expected])
    }

    func testEmptyInputAndYearBoundaries() throws {
        var input = fixture(reference: date(2026, 12, 30, 23))
        let empty = YearInReviewAggregator.build(input: input)
        XCTAssertFalse(empty.hasAnyData)
        XCTAssertTrue(empty.slides.isEmpty)
        XCTAssertEqual(empty.activeDaysCount, 0)
        XCTAssertEqual(empty.periodStart, date(2026, 1, 1))
        XCTAssertEqual(empty.periodEndExclusive, date(2026, 12, 31))
        XCTAssertEqual(empty.periodEnd, date(2026, 12, 31).addingTimeInterval(-1))
        XCTAssertTrue(empty.isYearInProgress)

        input.referenceDate = date(2026, 12, 31, 0)
        let lastDay = YearInReviewAggregator.build(input: input)
        XCTAssertFalse(lastDay.isYearInProgress)
        XCTAssertEqual(lastDay.periodEndExclusive, date(2027, 1, 1))

        input.year = 2027
        input.diaryEntries = [diary(date(2027, 1, 2))]
        XCTAssertFalse(YearInReviewAggregator.build(input: input).hasAnyData)
    }

    func testCivilYears_keepGregorianBoundariesWithEraCalendars() throws {
        let reference = date(2026, 12, 4)
        let days = [date(2018, 4, 1), date(2026, 4, 1), date(2025, 12, 31, 16)]
        for identifier in [Calendar.Identifier.japanese, .buddhist] {
            var source = Calendar(identifier: identifier)
            source.locale = Locale(identifier: "ja_JP")
            source.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
            source.firstWeekday = 2
            source.minimumDaysInFirstWeek = 4
            let years = YearInReviewYearsInput(
                referenceDate: reference, calendar: source,
                healthSummaries: days.map { day in
                    var summary = HealthSummary(date: day)
                    summary.steps = 1
                    return summary
                }
            )
            XCTAssertEqual(YearInReviewAggregator.availableYears(from: years), [2026, 2018])
            XCTAssertTrue(YearInReviewAggregator.hasData(for: 2018, from: years))
            let period = try XCTUnwrap(YearInReviewPeriod(year: 2026, referenceDate: reference, calendar: source))
            XCTAssertEqual(period.calendar.identifier, .gregorian)
            XCTAssertEqual(period.calendar.locale, source.locale)
            XCTAssertEqual(period.calendar.timeZone, source.timeZone)
            XCTAssertEqual(period.calendar.firstWeekday, 2)
            XCTAssertEqual(period.calendar.minimumDaysInFirstWeek, 4)
            XCTAssertEqual(period.start, date(2025, 12, 31, 15))
            XCTAssertEqual(period.endExclusive, date(2026, 12, 4, 15))

            var input = fixture(reference: reference)
            input.calendar = source
            input.healthSummaries = years.healthSummaries
            let report = YearInReviewAggregator.build(input: input)
            XCTAssertEqual(report.activeDaysCount, 2)
            XCTAssertEqual(report.periodStart, period.start)
            XCTAssertEqual(report.periodEndExclusive, period.endExclusive)
        }
    }

    func testAllData_scheduleAndHealthHighlightsFollowTheirSummaries() throws {
        let day = date(2026, 2, 2)
        let habit = makeHabit("Read", created: day)
        var input = fixture()
        input.localEvents = [event("Plan", day, day.addingTimeInterval(3600))]
        input.tasks = [Task(title: "Done", isCompleted: true, completedAt: day)]
        input.habits = [habit]
        input.habitRecords = [completion(habit, day)]
        input.diaryEntries = [diary(day, "Today", mood: .high, locations: [location("Park")], photos: ["walk.jpg", "walk.mov"])]
        var health = HealthSummary(date: day)
        health.steps = 2000
        health.sleepHours = 8
        input.healthSummaries = [health]

        let report = YearInReviewAggregator.build(input: input)
        XCTAssertEqual(report.slides.map(\.id), [
            .cover, .scheduleAndTasks, .busiestWeek, .habits, .diaryAndEmotions, .moodWave, .photoFilmRoll,
            .footprintMap, .homePlaces, .stepsHighlight, .mostWalkedDay, .sleepAndFitness,
            .personality, .shareCard, .letterPrompt, .closing
        ])
        XCTAssertEqual(report.slides.count, 16)
        guard case let .scheduleAndTasks(schedule)? = report.slides.first(where: { $0.id == .scheduleAndTasks }),
              case let .stepsHighlight(steps)? = report.slides.first(where: { $0.id == .stepsHighlight }) else {
            return XCTFail("Missing schedule or steps")
        }
        let week = try XCTUnwrap(schedule.busiestWeek)
        let walkedDay = try XCTUnwrap(steps.mostWalkedDay)
        XCTAssertEqual(report.slides.first(where: { $0.id == .busiestWeek }), .busiestWeek(week))
        XCTAssertEqual(report.slides.first(where: { $0.id == .mostWalkedDay }), .mostWalkedDay(walkedDay))
        guard case let .cover(cover)? = report.slides.first else { return XCTFail("Missing cover") }
        XCTAssertEqual(cover.highlights, [.events(1), .tasks(1), .habits(1), .diaryDays(1), .photos(2), .spots(1), .steps(2000)])
        XCTAssertEqual(cover.highlights.map(\.id), ["events", "tasks", "habits", "diaryDays", "photos", "spots", "steps"])
        XCTAssertEqual(cover.highlights.map(\.count), [1, 1, 1, 1, 2, 1, 2000])
        XCTAssertEqual(report.activeDaysCount, 1)
        XCTAssertEqual(YearInReviewAggregator.build(input: input), report)
    }

    func testSparseData_keepsOnlyMeaningfulSlides() throws {
        var input = fixture()
        input.diaryEntries = [diary(date(2026, 6, 1), "An entry")]
        var weather = HealthSummary(date: date(2026, 6, 2))
        weather.weatherCondition = "Cloudy"
        weather.steps = 0
        input.healthSummaries = [weather]
        let report = YearInReviewAggregator.build(input: input)
        XCTAssertEqual(report.slides.map(\.id), [.cover, .diaryAndEmotions, .personality, .shareCard, .letterPrompt, .closing])
        guard case let .cover(diaryCover)? = report.slides.first else { return XCTFail("Missing cover") }
        XCTAssertEqual(diaryCover.highlights, [.diaryDays(1)])
        XCTAssertEqual(report.activeDaysCount, 1)

        input.diaryEntries = []
        input.tasks = [Task(title: "Done", endDate: date(2026, 6, 1), isCompleted: true)]
        let taskReport = YearInReviewAggregator.build(input: input)
        XCTAssertEqual(taskReport.slides.map(\.id), [.cover, .scheduleAndTasks, .personality, .shareCard, .letterPrompt, .closing])
        guard case let .cover(taskCover)? = taskReport.slides.first else { return XCTFail("Missing cover") }
        XCTAssertEqual(taskCover.highlights, [.tasks(1)])
        guard case let .scheduleAndTasks(schedule) = taskReport.slides[1] else { return XCTFail("Missing schedule") }
        XCTAssertNil(schedule.busiestWeek)
        XCTAssertNil(schedule.onTimeCompletionRate)
    }

    func testLetterOnlyReport_keepsTheEndingWithNoCoverHighlights() {
        let day = date(2026, 6, 1)
        var input = fixture()
        input.letters = [Letter(createdAt: day, deliveryDate: day, status: .opened, openedAt: day)]

        let report = YearInReviewAggregator.build(input: input)
        XCTAssertTrue(report.hasAnyData)
        XCTAssertEqual(report.slides.map(\.id), [.cover, .personality, .shareCard, .letterPrompt, .closing])
        guard case let .cover(cover)? = report.slides.first else { return XCTFail("Missing cover") }
        XCTAssertTrue(cover.highlights.isEmpty)
    }

    func testSchedule_expandsExceptionsClipsAndHonorsWeekStart() throws {
        var input = fixture(reference: date(2026, 1, 5, 8))
        let friday = date(2026, 1, 2, 10)
        let saturday = date(2026, 1, 3, 10)
        let sunday = date(2026, 1, 4, 10)
        let monday = date(2026, 1, 5, 10)
        var series = event("Daily", friday, friday.addingTimeInterval(3600))
        series.recurrenceRule = EventRecurrenceRule(frequency: .daily, until: sunday, timeZoneIdentifier: "UTC")
        let carryOver = event("Midnight", date(2025, 12, 31, 23), date(2026, 1, 1, 1), category: "Home")
        let crossingEnd = event("Late", date(2026, 1, 5, 23), date(2026, 1, 6, 3))
        input.localEvents = [series, carryOver, crossingEnd, event("Future", date(2026, 1, 6), date(2026, 1, 7))]
        input.calendarExceptions = [
            CalendarEventException(seriesID: series.id, originalStartDate: saturday),
            CalendarEventException(seriesID: series.id, originalStartDate: sunday,
                                   replacement: event("Moved", monday, monday.addingTimeInterval(3 * 3600)))
        ]
        let external = event("External", date(2026, 1, 4), date(2026, 1, 5), category: "Home", allDay: true)
        input.externalEvents = [external, external]
        input.tasks = [
            Task(title: "On time", endDate: date(2026, 1, 5), priority: .high, isCompleted: true, completedAt: monday),
            Task(title: "Late", endDate: date(2026, 1, 1), isCompleted: true, completedAt: friday),
            Task(title: "Due fallback", endDate: sunday, isCompleted: true),
            Task(title: "Start fallback", startDate: date(2026, 1, 1), isCompleted: true),
            Task(title: "Prior year", endDate: sunday, isCompleted: true, completedAt: date(2025, 12, 31)),
            Task(title: "Incomplete", endDate: saturday)
        ]
        let habit = makeHabit("Short", created: date(2026, 1, 4))
        input.habits = [habit]
        input.habitRecords = [completion(habit, monday)]
        input.diaryEntries = [diary(monday, "Busy", mood: .high)]
        var health = HealthSummary(date: monday)
        health.sleepHours = 8
        input.healthSummaries = [health]

        let report = YearInReviewAggregator.build(input: input)
        guard case let .scheduleAndTasks(schedule) = report.slides[1] else { return XCTFail("Missing schedule") }
        XCTAssertEqual(report.activeDaysCount, 4)
        XCTAssertEqual(schedule.totalEvents, 5)
        XCTAssertEqual(schedule.allDayEventsCount, 1)
        XCTAssertEqual(schedule.totalScheduledHours, 6)
        XCTAssertEqual(schedule.categoryBreakdown.map(\.categoryName), ["Work", "Home"])
        XCTAssertEqual(schedule.categoryBreakdown.first?.shareRatio, 3.0 / 5)
        XCTAssertEqual(schedule.completedTasksCount, 4)
        XCTAssertEqual(schedule.highPriorityCompletedCount, 1)
        XCTAssertEqual(schedule.onTimeCompletionRate, 0.5)
        let week = try XCTUnwrap(schedule.busiestWeek)
        XCTAssertEqual(week.weekStart, date(2026, 1, 4))
        XCTAssertEqual(week.weekEnd, date(2026, 1, 10))
        XCTAssertEqual(week.eventCount, 3)
        XCTAssertEqual(week.scheduledHours, 4)
        XCTAssertEqual(week.completedTasksCount, 2)
        XCTAssertEqual(week.averageMood, 4)
        XCTAssertEqual(week.averageSleepHours, 8)
        XCTAssertEqual(week.habitCompletionRate, 0.5)

        input.weekStart = .monday
        guard case let .scheduleAndTasks(mondaySchedule) = YearInReviewAggregator.build(input: input).slides[1]
        else { return XCTFail("Missing Monday schedule") }
        XCTAssertEqual(mondaySchedule.busiestWeek?.weekStart, date(2025, 12, 29))
        XCTAssertEqual(mondaySchedule.busiestWeek?.eventCount, 3)
    }

    func testMultiDayEventsAndDateOnlyRecords_followVisibleCivilDates() {
        var input = fixture(reference: date(2026, 1, 5, 12))
        let storedMidnight = date(2025, 12, 31, 15)
        let storedEnd = date(2026, 1, 2, 15)
        input.localEvents = [CalendarEvent(
            title: "Two days", startDate: storedMidnight, endDate: storedEnd, calendarName: "Travel",
            isAllDay: true, dateOnlyTimeZoneIdentifier: "Asia/Tokyo"
        )]
        input.diaryEntries = [
            DiaryEntry(date: storedMidnight, text: "First day", dateOnlyTimeZoneIdentifier: "Asia/Tokyo", mood: nil, conditionScore: nil)
        ]
        input.tasks = [Task(title: "Legacy", endDate: storedMidnight, isCompleted: true, dateOnlyTimeZoneIdentifier: "Asia/Tokyo")]
        let report = YearInReviewAggregator.build(input: input)
        XCTAssertEqual(report.activeDaysCount, 2)
        guard case let .scheduleAndTasks(schedule) = report.slides[1] else { return XCTFail("Missing schedule") }
        XCTAssertEqual(schedule.completedTasksCount, 1)
        XCTAssertEqual(schedule.totalEvents, 1)
        XCTAssertEqual(schedule.totalScheduledHours, 0)
    }

    func testHabits_countsScheduledDaysDuplicatesAndArchiveBoundaries() throws {
        let jan1 = date(2026, 1, 1)
        let jan2 = date(2026, 1, 2)
        let jan3 = date(2026, 1, 3)
        let jan5 = date(2026, 1, 5)
        let jan6 = date(2026, 1, 6)
        var input = fixture(reference: jan6)
        let archived = makeHabit("Archived", created: jan1, archived: jan3)
        let weekdays = makeHabit("Weekdays", schedule: .weekdays, created: jan2)
        let custom = makeHabit("Custom", schedule: .custom(days: [.friday, .monday, .tuesday]), created: date(2025, 12, 30))
        input.habits = [archived, weekdays, custom]
        input.habitRecords = [
            completion(archived, jan1), completion(archived, jan2), completion(archived, jan2.addingTimeInterval(8000)),
            completion(archived, jan3), completion(weekdays, jan2), completion(weekdays, jan3), completion(weekdays, jan5),
            completion(custom, date(2025, 12, 30)), completion(custom, jan2), completion(custom, jan5), completion(custom, jan6)
        ]
        let report = YearInReviewAggregator.build(input: input)
        guard case let .habits(data) = report.slides[1] else { return XCTFail("Missing habits") }
        XCTAssertEqual(report.activeDaysCount, 4)
        XCTAssertEqual(data.totalCompletions, 7)
        XCTAssertEqual(data.mvpHabit?.habitID, custom.id)
        XCTAssertEqual(data.mvpHabit?.longestStreak, 3)
        XCTAssertEqual(data.mvpHabit?.totalCompletions, 3)
        XCTAssertEqual(data.mvpHabit?.completionRate, 1)
        XCTAssertEqual(data.perfectDaysCount, 3)
        XCTAssertEqual(try XCTUnwrap(data.overallCompletionRate), 0.875, accuracy: 0.00001)
        XCTAssertEqual(data.strongestWeekday?.weekday, .friday)
        XCTAssertEqual(data.strongestWeekday?.completedCount, 3)
        XCTAssertEqual(data.grassDays.map(\.level), [4, 4, 0, 0, 4, 2])
        XCTAssertEqual(data.grassDays.last?.completionRatio, 0.5)
    }

    func testDiary_countsCharactersMatchesWholeHashtagsAndRanksBrightestDay() throws {
        let jan1 = date(2026, 1, 1)
        let jan2 = date(2026, 1, 2)
        let jan3 = date(2026, 1, 3)
        let feb2 = date(2026, 2, 2)
        let tag = EmotionTag(emoji: "☀️", name: "Joy", moodRange: 1...5)
        let text = String(repeating: "あ", count: 400) + " #Joy\n#Rest"
        var input = fixture()
        input.diaryEntries = [
            diary(jan1, "  " + text + "  ", mood: .veryHigh, condition: 5, photos: ["movie.mov"]),
            diary(jan2, "#Joy #Joy #Joyful", mood: .veryHigh, condition: 5, photos: ["still.jpg"]),
            diary(jan3, "#Joyful #Peace #Rest", mood: .high, condition: 4, photos: ["one.jpg", "two.jpg"]),
            diary(feb2, "#Peaceful", condition: 5)
        ]
        input.emotionTags = [tag, EmotionTag(emoji: "🌸", name: "Peace", moodRange: 1...5),
                             EmotionTag(emoji: "💤", name: "Rest", moodRange: 1...5),
                             EmotionTag(emoji: "🌙", name: "Peaceful", moodRange: 1...5)]
        input.localizedEmotionTagNames = [tag.id: "喜び"]

        let report = YearInReviewAggregator.build(input: input)
        guard case let .diaryAndEmotions(data) = report.slides[1],
              case let .moodWave(mood) = report.slides[2] else { return XCTFail("Missing diary or mood") }
        let count = text.count + "#Joy #Joy #Joyful".count + "#Joyful #Peace #Rest".count + "#Peaceful".count
        XCTAssertEqual(data.entriesCount, 4)
        XCTAssertEqual(data.uniqueDaysWritten, 4)
        XCTAssertEqual(data.longestWritingStreak, 3)
        XCTAssertEqual(data.totalCharacters, count)
        XCTAssertEqual(data.manuscriptPages, Double(count) / 400)
        XCTAssertEqual(data.paperbackPages, Double(count) / 600)
        XCTAssertEqual(data.paperbackBooks, Double(count) / 100_000)
        XCTAssertEqual(data.longestEntryDay?.date, jan1)
        XCTAssertEqual(data.topEmotionTags.map(\.name), ["Joy", "Rest", "Peace"])
        XCTAssertEqual(data.topEmotionTags.map(\.count), [2, 2, 1])
        XCTAssertEqual(data.topEmotionTags.first?.localizedName, "喜び")
        XCTAssertEqual(mood.monthlyAverages.map(\.month), Array(1...12))
        XCTAssertEqual(try XCTUnwrap(mood.monthlyAverages.first?.averageMood), 14.0 / 3, accuracy: 0.00001)
        XCTAssertEqual(mood.monthlyAverages[1].entryCount, 1)
        XCTAssertNil(mood.monthlyAverages[1].averageMood)
        XCTAssertEqual(mood.monthlyAverages[1].averageCondition, 5)
        XCTAssertNil(mood.monthlyAverages[2].averageCondition)
        XCTAssertEqual(mood.overallAverageCondition, 4.75)
        XCTAssertEqual(mood.brightestDay?.date, jan2)
        XCTAssertEqual(mood.brightestDay?.photoPath, "still.jpg")
    }

    func testFilmRoll_prioritizesFavoriteThenMoodThenPhotoCount() {
        var input = fixture()
        input.diaryEntries = [
            diary(date(2026, 1, 1), mood: .veryHigh, photos: ["happy.jpg"]),
            diary(date(2026, 1, 2), mood: .low, photos: ["first.jpg", "favorite.jpg"], favorite: "favorite.jpg"),
            diary(date(2026, 2, 1), mood: .veryHigh, condition: 4, photos: ["second.jpg", "two.jpg"]),
            diary(date(2026, 2, 2), mood: .veryHigh, condition: 5, photos: ["front.mov", "happy-still.jpg"]),
            diary(date(2026, 2, 3), mood: .low, photos: ["other.jpg"], favorite: "missing.jpg"),
            diary(date(2026, 3, 1), photos: ["one.jpg", "three.jpg"]),
            diary(date(2026, 3, 2), photos: ["newer.jpg"]),
            diary(date(2026, 4, 1), photos: ["video.MP4"]),
            diary(date(2026, 5, 1), mood: .high),
            diary(date(2026, 5, 2), mood: .neutral)
        ]
        let report = YearInReviewAggregator.build(input: input)
        guard case let .photoFilmRoll(data) = report.slides[3] else { return XCTFail("Missing film roll") }
        XCTAssertEqual(data.totalMediaCount, 12)
        XCTAssertEqual(data.totalPhotoCount, 10)
        XCTAssertEqual(data.totalVideoCount, 2)
        XCTAssertEqual(data.months.map(\.month), Array(1...12))
        XCTAssertEqual(data.months[0].representativeMediaPath, "favorite.jpg")
        XCTAssertEqual(data.months[1].representativeMediaPath, "happy-still.jpg")
        XCTAssertEqual(data.months[1].sampleDate, date(2026, 2, 2))
        XCTAssertEqual(data.months[2].representativeMediaPath, "one.jpg")
        XCTAssertEqual(data.months[3].representativeMediaPath, "video.MP4")
        XCTAssertTrue(data.months[3].isVideo)
        XCTAssertEqual(data.months[4].fallbackMood, .high)
        XCTAssertNil(data.months[4].sampleDate)
        XCTAssertEqual(data.months[11].mediaCount, 0)
    }

    func testSharePhotoCandidates_prioritizeDefaultAndMonthsThenCapRankedStills() throws {
        var input = fixture(reference: date(2026, 12, 4))
        let bulkPhotos = (1...30).map { "extra-\($0).jpg" }
        input.diaryEntries = [
            diary(date(2026, 1, 1), mood: .neutral, photos: bulkPhotos),
            diary(date(2026, 1, 3), mood: .high, photos: ["january.jpg", "january-extra.jpg"]),
            diary(date(2026, 2, 3), mood: .high, photos: ["january.jpg", "february-extra.jpg"]),
            diary(date(2026, 3, 3), mood: .neutral, photos: ["march.jpg"]),
            diary(date(2026, 4, 3), mood: .veryHigh, photos: ["clip.MP4"]),
            diary(date(2026, 5, 3), mood: .low, photos: ["may.jpg"]),
            diary(date(2026, 12, 3), mood: .veryHigh,
                  photos: ["movie.mov", "default.jpg", "december-extra.jpg"], favorite: "default.jpg"),
            diary(date(2026, 12, 5), mood: .veryHigh, photos: ["future.jpg"], favorite: "future.jpg"),
            diary(date(2025, 12, 31), mood: .veryHigh, photos: ["previous-year.jpg"], favorite: "previous-year.jpg")
        ]
        let report = YearInReviewAggregator.build(input: input)
        guard case let .shareCard(summary)? = report.slides.first(where: { $0.id == .shareCard }) else {
            return XCTFail("Missing share card")
        }
        let paths = summary.photoCandidates.map(\.path)
        let expectedPrefix = ["default.jpg", "january.jpg", "march.jpg", "may.jpg", "december-extra.jpg", "february-extra.jpg", "january-extra.jpg"]
        XCTAssertEqual(paths, expectedPrefix + Array(bulkPhotos.prefix(17)))
        XCTAssertEqual(paths.count, 24)
        XCTAssertEqual(Set(paths).count, paths.count)
        XCTAssertEqual(paths.first, summary.representativePhotoPath)
        XCTAssertEqual(summary.photoCandidates.first, YearInReviewSharePhotoCandidate(
            path: "default.jpg", date: date(2026, 12, 3), month: 12
        ))
        XCTAssertEqual(summary.photoCandidates.dropFirst().first, YearInReviewSharePhotoCandidate(
            path: "january.jpg", date: date(2026, 1, 3), month: 1
        ))
        XCTAssertEqual(summary.photoCandidates.map(\.id), paths)

        let chosenPath = "february-extra.jpg"
        let chosen = summary.applying(YearInReviewShareOptions(includeRepresentativePhoto: true, selectedPhotoPath: chosenPath))
        XCTAssertEqual(chosen.representativePhotoPath, chosenPath)
        XCTAssertFalse(chosen.representativePhotoIsVideo)

        let hidden = summary.applying(YearInReviewShareOptions(includeRepresentativePhoto: false, selectedPhotoPath: chosenPath))
        XCTAssertNil(hidden.representativePhotoPath)
        XCTAssertFalse(hidden.representativePhotoIsVideo)
        XCTAssertEqual(hidden.photoCandidates, summary.photoCandidates)

        for invalidPath in ["unknown.jpg", "clip.MP4", "extra-30.jpg"] {
            let fallback = summary.applying(YearInReviewShareOptions(includeRepresentativePhoto: true, selectedPhotoPath: invalidPath))
            XCTAssertEqual(fallback.representativePhotoPath, "default.jpg", invalidPath)
            XCTAssertFalse(fallback.representativePhotoIsVideo)
        }
    }

    func testSharePhotoCandidates_videoOnlyYearKeepsDefaultAndOffersNoStillChoices() {
        var input = fixture()
        input.diaryEntries = [diary(date(2026, 1, 3), photos: ["clip.MP4"])]
        let report = YearInReviewAggregator.build(input: input)
        guard case let .shareCard(summary)? = report.slides.first(where: { $0.id == .shareCard }) else {
            return XCTFail("Missing share card")
        }
        XCTAssertTrue(summary.photoCandidates.isEmpty)
        let enabled = summary.applying(YearInReviewShareOptions(includeRepresentativePhoto: true))
        XCTAssertEqual(enabled.representativePhotoPath, "clip.MP4")
        XCTAssertTrue(enabled.representativePhotoIsVideo)
        let hidden = summary.applying(YearInReviewShareOptions())
        XCTAssertNil(hidden.representativePhotoPath)
        XCTAssertFalse(hidden.representativePhotoIsVideo)
    }

    func testFootprint_groupsByPlaceAndDayAndRanksTags() throws {
        var input = fixture()
        let first = date(2026, 1, 1)
        input.diaryEntries = [
            diary(first, locations: [location(" Cafe ", tags: ["Friends", "Food", "Study", "Quiet", "Music"])]),
            diary(first.addingTimeInterval(60), locations: [location("CAFE", lat: 35.0002, tags: [" friends ", "Drinks"])]),
            diary(date(2026, 2, 1), locations: [location("Cafe", lat: 35.0001, tags: ["Friends"])]),
            diary(date(2026, 3, 1), locations: [location("Cafe", lat: 36, tags: ["Travel"])]),
            diary(date(2026, 4, 1), locations: [location("Library", lat: 35.01, tags: ["Study"])]),
            diary(date(2026, 5, 1), locations: [location("Park", lat: 35.02, tags: ["Friends"])])
        ]
        let friends = LocationVisitTagDefinition(name: "Friends", sortOrder: 1, createdAt: first, colorHex: "#123456")
        input.locationVisitTagDefinitions = [friends]
        let slides = YearInReviewAggregator.build(input: input).slides
        guard case let .footprintMap(map) = slides[2],
              case let .homePlaces(home) = slides[3] else { return XCTFail("Missing map or places") }
        XCTAssertEqual(map.uniqueSpotCount, 4)
        XCTAssertEqual(map.totalVisitCount, 5)
        XCTAssertEqual(map.monthlyCumulativeCounts, [1, 1, 2, 3, 4, 4, 4, 4, 4, 4, 4, 4])
        XCTAssertEqual(map.monthlyPins.map(\.firstVisitMonth), [1, 3, 4, 5])
        XCTAssertEqual(map.monthlyPins.first?.visitMonths, [1, 2])
        XCTAssertEqual(map.monthlyPins.first?.visitCount, 2)
        XCTAssertEqual(map.monthlyPins.first?.primaryTagName, "Friends")
        XCTAssertEqual(map.monthlyPins.first?.primaryTagColorHex, friends.colorHex)
        XCTAssertEqual(map.farthestSpot?.visitDate, date(2026, 3, 1))
        XCTAssertEqual(try XCTUnwrap(map.farthestSpot?.distanceKm), 111, accuracy: 1)
        XCTAssertEqual(home.topPlaces.map(\.name), ["Cafe", "Park", "Library"])
        XCTAssertEqual(home.topVisitTags.map(\.name), ["Friends", "Study", "Drinks", "Food", "Music"])
        XCTAssertEqual(home.topVisitTags.map(\.count), [3, 2, 1, 1, 1])
    }

    func testFootprint_ordersPinsByFirstCivilDayThenVisitCountAndName() throws {
        var input = fixture()
        input.calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Tokyo"))
        input.diaryEntries = [
            diary(date(2026, 3, 9, 2), locations: [location("Later"), location("Frequent")]),
            diary(date(2026, 3, 8, 2), locations: [location("Beta"), location("Alpha"), location("Frequent")])
        ]

        let map = try XCTUnwrap(footprintData(YearInReviewAggregator.build(input: input)))
        let firstDay = date(2026, 3, 7, 15)
        let secondDay = date(2026, 3, 8, 15)
        XCTAssertEqual(map.monthlyPins.map(\.firstVisitDate), [firstDay, firstDay, firstDay, secondDay])
        XCTAssertEqual(map.monthlyPins.map(\.name), ["Frequent", "Alpha", "Beta", "Later"])
        XCTAssertEqual(map.monthlyPins.map(\.visitCount), [2, 1, 1, 1])
    }

    func testTopPlace_hidesAddressDerivedNamesFromSharing() throws {
        for (name, address, expectedShareName) in [
            ("123 Main St", " 123 MAIN\n St ", nil as String?),
            ("123 Main St 201", "123 Main St", nil),
            ("123 Main St", "Vancouver, BC, 123 Main St", nil),
            ("道玄坂１-２-３", "東京都渋谷区道玄坂１-２-３", nil),
            ("スターバックス", "東京都渋谷区 1-2-3 スターバックス", "スターバックス"),
            ("SHIBUYA109", "東京都渋谷区道玄坂2-29-1", "SHIBUYA109")
        ] {
            let addressLater = DiaryLocation(name: name, address: address, latitude: 35, longitude: 139, mapItemURL: nil)
            var input = fixture()
            input.diaryEntries = [
                diary(date(2026, 1, 1), locations: [location(name)]),
                diary(date(2026, 1, 2), locations: [addressLater]),
                diary(date(2026, 1, 3), locations: [location("Runner-up")])
            ]
            let report = YearInReviewAggregator.build(input: input)
            guard case let .homePlaces(home)? = report.slides.first(where: { $0.id == .homePlaces }),
                  case let .shareCard(summary)? = report.slides.first(where: { $0.id == .shareCard }) else {
                return XCTFail("Missing places or share card")
            }
            XCTAssertEqual(home.topPlaces.map(\.name), [name, "Runner-up"])
            XCTAssertEqual(summary.topPlaceName, expectedShareName, name)
        }
    }

    func testFarthestSpot_usesShortestLongitudeArcForOneOffVisits() throws {
        let cases: [(first: CLLocation, second: CLLocation, midpoint: CLLocation)] = [
            (.init(latitude: 0, longitude: 179.9), .init(latitude: 0, longitude: -179.9),
             .init(latitude: 0, longitude: 180)),
            (.init(latitude: 35.68, longitude: 139.76), .init(latitude: 21.31, longitude: -157.83),
             .init(latitude: 28.495, longitude: 170.965))
        ]
        for (first, second, midpoint) in cases {
            var input = fixture()
            input.diaryEntries = [
                diary(date(2026, 1, 1), locations: [
                    DiaryLocation(name: "First", address: nil, latitude: first.coordinate.latitude,
                                  longitude: first.coordinate.longitude, mapItemURL: nil)
                ]),
                diary(date(2026, 2, 1), locations: [
                    DiaryLocation(name: "Second", address: nil, latitude: second.coordinate.latitude,
                                  longitude: second.coordinate.longitude, mapItemURL: nil)
                ])
            ]
            let map = try XCTUnwrap(footprintData(YearInReviewAggregator.build(input: input)))
            let distance = try XCTUnwrap(map.farthestSpot?.distanceKm)
            XCTAssertEqual(distance, max(midpoint.distance(from: first), midpoint.distance(from: second)) / 1000, accuracy: 0.1)
        }
    }

    func testFootprintFinalMonth_tracksReportEnd() throws {
        var input = fixture(reference: date(2026, 3, 15))
        input.diaryEntries = [diary(date(2026, 1, 1), locations: [location("Park")])]
        XCTAssertEqual(footprintData(YearInReviewAggregator.build(input: input))?.finalMonth, 3)
        input.referenceDate = date(2027, 3, 15)
        XCTAssertEqual(footprintData(YearInReviewAggregator.build(input: input))?.finalMonth, 12)
    }

    func testSteps_distancesAndPrivateCrossLink() throws {
        let day = date(2026, 4, 1)
        var input = fixture()
        input.locale = Locale(identifier: "ja_JP")
        var summary = HealthSummary(date: day.addingTimeInterval(3600))
        summary.steps = 300_000
        var zero = HealthSummary(date: date(2026, 4, 2))
        zero.steps = 0
        input.healthSummaries = [summary, zero]
        input.diaryEntries = [
            diary(day, "  First line\r\n  " + String(repeating: "あ", count: 130),
                  mood: .high, locations: [location("Park", photos: ["still.jpg"]), location(" park ")],
                  photos: ["movie.mov", "still.jpg"])
        ]
        let steps = try XCTUnwrap(stepsData(YearInReviewAggregator.build(input: input)))
        XCTAssertEqual(steps.totalSteps, 300_000)
        XCTAssertEqual(steps.recordedDays, 2)
        XCTAssertEqual(steps.averageDailySteps, 150_000)
        XCTAssertEqual(steps.estimatedDistanceKm, 216, accuracy: 0.000001)
        guard case let .tokyoOsakaTrips(count) = steps.distanceComparison else { return XCTFail("Wrong distance case") }
        XCTAssertEqual(count, 216.0 / 500, accuracy: 0.000001)
        let best = try XCTUnwrap(steps.mostWalkedDay)
        let snippet = try XCTUnwrap(best.diarySnippet)
        XCTAssertEqual(best.date, day)
        XCTAssertEqual(best.photoPath, "still.jpg")
        XCTAssertFalse(best.isVideo)
        XCTAssertEqual(best.locationNames, ["Park"])
        XCTAssertEqual(best.mood, .high)
        XCTAssertTrue(snippet.hasPrefix("First line あ"))
        XCTAssertTrue(snippet.hasSuffix("…"))
        XCTAssertEqual(snippet.count, 120)
        XCTAssertFalse(snippet.contains("\n"))

        input.isDiaryTextHidden = true
        input.locale = Locale(identifier: "en_US")
        let hidden = try XCTUnwrap(stepsData(YearInReviewAggregator.build(input: input)))
        XCTAssertNil(hidden.mostWalkedDay?.diarySnippet)
        XCTAssertEqual(hidden.mostWalkedDay?.photoPath, best.photoPath)
        guard case let .fullMarathons(marathons) = hidden.distanceComparison else { return XCTFail("Wrong distance case") }
        XCTAssertEqual(marathons, 216.0 / 42.195, accuracy: 0.000001)
    }

    func testDistanceComparison_switchesAtExactThresholds() {
        let ja = Locale(identifier: "ja")
        let en = Locale(identifier: "en")
        XCTAssertEqual(YearInReviewAggregator.distanceComparison(199, locale: ja), .yamanoteLoops(count: 199.0 / 34.5))
        XCTAssertEqual(YearInReviewAggregator.distanceComparison(200, locale: ja), .tokyoOsakaTrips(count: 0.4))
        XCTAssertEqual(YearInReviewAggregator.distanceComparison(1999, locale: ja), .tokyoOsakaTrips(count: 1999.0 / 500))
        XCTAssertEqual(YearInReviewAggregator.distanceComparison(2000, locale: ja), .japanLengthPercent(percent: 2000.0 / 3000 * 100))
        XCTAssertEqual(YearInReviewAggregator.distanceComparison(999, locale: en), .fullMarathons(count: 999.0 / 42.195))
        XCTAssertEqual(YearInReviewAggregator.distanceComparison(1000, locale: en),
                       .earthCircumferencePercent(percent: 1000.0 / 40_075 * 100, marathons: 1000.0 / 42.195))
    }

    func testSleepAndFitness_usesCircularTimeAndMeasuredRingGoals() throws {
        var input = fixture()
        var first = fitnessDay(date(2026, 3, 10))
        first.fitnessMoveMode = .energy
        first.sleepHours = 6
        first.sleepStart = date(2026, 3, 9, 23, 30)
        first.sleepEnd = date(2026, 3, 10, 5, 30)
        first.sleepStages = [SleepStage(start: date(2026, 3, 10, 1), end: date(2026, 3, 10, 2), stage: .deep)]
        var second = fitnessDay(date(2026, 3, 11))
        second.fitnessMoveMode = .time
        second.activeEnergy = nil
        second.activeEnergyGoal = nil
        second.sleepHours = 8
        second.sleepStart = date(2026, 3, 11, 0, 30)
        second.sleepEnd = date(2026, 3, 11, 6, 30)
        var missingMove = fitnessDay(date(2026, 3, 12))
        missingMove.activeEnergyGoal = nil
        var missingStand = fitnessDay(date(2026, 3, 13))
        missingStand.standHoursGoal = 0
        var zeroTime = fitnessDay(date(2026, 3, 14))
        zeroTime.moveMinutesGoal = 0
        zeroTime.fitnessMoveMode = .time
        var missingExercise = fitnessDay(date(2026, 3, 15))
        missingExercise.exerciseMinutesGoal = nil

        input.healthSummaries = [first, second, missingMove, missingStand, zeroTime, missingExercise]
        let data = try XCTUnwrap(sleepData(YearInReviewAggregator.build(input: input)))
        XCTAssertEqual(data.recordedSleepDays, 2)
        XCTAssertEqual(data.totalSleepHours, 14)
        XCTAssertEqual(data.averageSleepHours, 7)
        XCTAssertEqual(data.averageBedtimeMinutes, 0)
        XCTAssertEqual(data.averageWakeTimeMinutes, 360)
        XCTAssertEqual(data.chronotype, .earlyBird)
        XCTAssertEqual(data.bestSleepDay?.date, first.date)
        XCTAssertEqual(data.bestSleepDay?.deepSleepMinutes, 60)
        XCTAssertEqual(data.latestBedtimeDay?.date, second.date)
        XCTAssertEqual(data.latestBedtimeDay?.bedtime, second.sleepStart)
        XCTAssertEqual(data.allThreeRingsClosedDays, 2)
        XCTAssertEqual(data.totalActiveEnergyKcal, 2500)
        XCTAssertEqual(data.totalExerciseMinutes, 180)

        var afternoonNap = HealthSummary(date: date(2026, 3, 16))
        afternoonNap.sleepHours = 1
        afternoonNap.sleepStart = date(2026, 3, 16, 15)
        input.healthSummaries.append(afternoonNap)
        XCTAssertEqual(sleepData(YearInReviewAggregator.build(input: input))?.latestBedtimeDay?.date, second.date)

        second.sleepEnd = date(2026, 3, 11, 10)
        input.healthSummaries = [second]
        let night = try XCTUnwrap(sleepData(YearInReviewAggregator.build(input: input)))
        XCTAssertEqual(night.chronotype, .nightOwl)
        XCTAssertEqual(night.bestSleepDay?.date, second.date)
        XCTAssertNil(night.bestSleepDay?.deepSleepMinutes)
    }

    func testHealthActivity_countsExerciseAndMeasuredRingsAndSkipsEmptyDays() throws {
        var exercise = HealthSummary(date: date(2026, 1, 1))
        exercise.exerciseMinutes = 45
        var empty = HealthSummary(date: date(2026, 1, 2))
        empty.steps = 0
        empty.activeEnergy = 0
        empty.sleepHours = 0
        var input = fixture()
        input.healthSummaries = [exercise, empty]
        let report = YearInReviewAggregator.build(input: input)
        XCTAssertEqual(report.activeDaysCount, 1)
        let exerciseData = try XCTUnwrap(sleepData(report))
        XCTAssertEqual(exerciseData.totalExerciseMinutes, 45)
        XCTAssertNil(exerciseData.allThreeRingsClosedDays)

        var measured = fitnessDay(date(2026, 1, 3))
        measured.activeEnergy = 0
        measured.exerciseMinutes = 0
        measured.standHours = 0
        input.healthSummaries = [measured]
        XCTAssertEqual(YearInReviewAggregator.build(input: input).activeDaysCount, 0)
        measured.activeEnergy = 10
        input.healthSummaries = [measured]
        XCTAssertEqual(sleepData(YearInReviewAggregator.build(input: input))?.allThreeRingsClosedDays, 0)

        measured.fitnessMoveMode = .time
        measured.moveMinutesGoal = 0
        XCTAssertFalse(YearInReviewAggregator.hasEvaluatedRingGoals(measured))
    }

    func testLatestBedtime_excludesNightStartedBeforeReviewYear() throws {
        var boundary = HealthSummary(date: date(2026, 1, 1))
        boundary.sleepHours = 7
        boundary.sleepStart = date(2025, 12, 31, 23, 50)
        boundary.sleepEnd = date(2026, 1, 1, 7)
        var input = fixture()
        input.healthSummaries = [boundary]
        let first = try XCTUnwrap(sleepData(YearInReviewAggregator.build(input: input)))
        XCTAssertEqual(first.recordedSleepDays, 1)
        XCTAssertNil(first.latestBedtimeDay)
        var inYear = HealthSummary(date: date(2026, 1, 2))
        inYear.sleepHours = 8
        inYear.sleepStart = date(2026, 1, 1, 23)
        inYear.sleepEnd = date(2026, 1, 2, 7)
        input.healthSummaries.append(inYear)
        XCTAssertEqual(sleepData(YearInReviewAggregator.build(input: input))?.latestBedtimeDay?.bedtime, inYear.sleepStart)
    }

    func testPersonality_ranksItsStrongestActivityAndIncludesEvidence() {
        var input = fixture()
        input.tasks = (1...100).map { Task(title: "Task \($0)", isCompleted: true, completedAt: date(2026, 1, 1)) }
        let report = YearInReviewAggregator.build(input: input)
        guard case let .personality(personality) = report.slides[2] else { return XCTFail("Missing personality") }
        XCTAssertEqual(personality.kind, .taskCrusher)
        XCTAssertEqual(personality.symbolName, "checklist")
        XCTAssertEqual(personality.evidence, [.tasksCompleted(100)])

        input.tasks = []
        let habit = makeHabit("Read", created: date(2026, 1, 1))
        input.habits = [habit]
        input.habitRecords = (1...14).map { completion(habit, date(2026, 1, $0)) }
        guard case let .personality(habitPersonality) = YearInReviewAggregator.build(input: input).slides[2]
        else { return XCTFail("Missing habit personality") }
        XCTAssertEqual(habitPersonality.kind, .habitMaster)
        XCTAssertEqual(habitPersonality.evidence, [.habitStreak(14), .perfectHabitDays(14)])
    }

    func testPersonalityCatalog_hasEightDistinctKindsAndUsesNonStarSymbols() {
        let kinds = YearInReviewPersonalityKind.allCases
        XCTAssertEqual(kinds.count, 8)
        XCTAssertEqual(Set(kinds.map(\.id)).count, 8)
        XCTAssertEqual(kinds.map(\.symbolName), [
            "map.fill", "checkmark.seal.fill", "checklist", "book.fill", "moon.fill", "sunrise.fill", "person.2.fill",
            "circle.hexagongrid.fill"
        ])
        XCTAssertTrue(kinds.allSatisfy { !$0.symbolName.contains("star") && !$0.symbolName.contains("sparkles") })
    }

    func testPersonality_classifiesRemainingPatternsAndStaysBalancedForSparseData() throws {
        func result(_ input: YearInReviewInput) throws -> YearInReviewPersonality {
            let report = YearInReviewAggregator.build(input: input)
            let data = report.slides.compactMap { slide -> YearInReviewPersonality? in
                if case let .personality(personality) = slide { return personality }
                return nil
            }
            let personality = try XCTUnwrap(data.first)
            XCTAssertLessThanOrEqual(personality.evidence.count, 3)
            XCTAssertEqual(personality.symbolName, personality.kind.symbolName)
            return personality
        }

        var input = fixture()
        input.diaryEntries = [diary(date(2026, 1, 1))]
        XCTAssertEqual(try result(input).kind, .balancedAllRounder)

        input.diaryEntries = (1...20).map { diary(date(2026, 1, $0)) }
        let story = try result(input)
        XCTAssertEqual(story.kind, .storyteller)
        XCTAssertEqual(story.evidence, [.diaryDays(20)])

        input.diaryEntries = (1...20).map { day in
            diary(date(2026, 1, day), locations: [location("Spot \(day)")])
        }
        let explorer = try result(input)
        XCTAssertEqual(explorer.kind, .explorer)
        XCTAssertEqual(explorer.evidence, [.uniqueSpots(20)])

        input.diaryEntries = (1...12).map { diary(date(2026, 1, $0), locations: [location("Home", tags: ["Family"])]) }
        let social = try result(input)
        XCTAssertEqual(social.kind, .socialConnector)
        XCTAssertEqual(social.evidence, [.visitTagTop(name: "Family", count: 12)])

        input.diaryEntries = (1...20).map { diary(date(2026, 1, $0)) }
        input.healthSummaries = (1...20).map { day in
            var summary = HealthSummary(date: date(2026, 1, day))
            summary.sleepHours = 8
            summary.sleepStart = date(2026, 1, day, 2)
            summary.sleepEnd = date(2026, 1, day, 10)
            return summary
        }
        let night = try result(input)
        XCTAssertEqual(night.kind, .nightCreator)
        XCTAssertEqual(night.evidence, [.lateBedtime(minutes: 120), .diaryDays(20)])

        input.diaryEntries = []
        input.healthSummaries = (1...28).map { day in
            var summary = HealthSummary(date: date(2026, 2, day))
            summary.sleepHours = 8
            summary.sleepStart = date(2026, 2, day - 1, 21)
            summary.sleepEnd = date(2026, 2, day, 5)
            return summary
        }
        let morning = try result(input)
        XCTAssertEqual(morning.kind, .morningSprinter)
        XCTAssertEqual(morning.evidence, [.earlyWake(minutes: 300)])
    }

    func testPersonality_balancesMultiPillarUsersSoExplorerDoesNotCrowdOutOtherTypes() throws {
        func personalityKind(
            events: Int = 0, tasks: Int = 0, streak: Int = 0, perfectDays: Int = 0,
            diaryDays: Int = 0, chars: Int = 0, spots: Int = 0, steps: Int = 0,
            socialTagCounts: [(String, Int)] = []
        ) -> YearInReviewPersonality {
            let schedule = (events > 0 || tasks > 0) ? YearInReviewScheduleData(
                totalEvents: events, allDayEventsCount: 0, totalScheduledHours: Double(events),
                categoryBreakdown: [], completedTasksCount: tasks, highPriorityCompletedCount: 0,
                onTimeCompletionRate: nil, busiestWeek: nil
            ) : nil
            let habits = (streak > 0 || perfectDays > 0) ? YearInReviewHabitData(
                totalCompletions: max(streak, perfectDays),
                mvpHabit: streak > 0 ? YearInReviewMVPHabit(
                    habitID: UUID(), title: "Stretch", iconName: "flame.fill", colorHex: "#00FF00",
                    longestStreak: streak, totalCompletions: streak, completionRate: 0.8
                ) : nil,
                perfectDaysCount: perfectDays, overallCompletionRate: 0.8, strongestWeekday: nil, grassDays: []
            ) : nil
            let diary = diaryDays > 0 ? YearInReviewDiaryData(
                entriesCount: diaryDays, uniqueDaysWritten: diaryDays, longestWritingStreak: min(diaryDays, 10),
                totalCharacters: chars, longestEntryDay: nil, topEmotionTags: []
            ) : nil
            let places = (spots > 0 || !socialTagCounts.isEmpty) ? YearInReviewAggregator.ReviewPlaces(
                footprint: YearInReviewFootprintData(
                    uniqueSpotCount: spots, totalVisitCount: spots, monthlyPins: [],
                    monthlyCumulativeCounts: Array(repeating: spots, count: 12), farthestSpot: nil, finalMonth: 12
                ),
                home: YearInReviewHomePlacesData(
                    topPlaces: [],
                    topVisitTags: socialTagCounts.map { YearInReviewRankedVisitTag(name: $0.0, count: $0.1, colorHex: nil) }
                ),
                shareSafeTopPlaceName: nil
            ) : nil
            let stepsData = steps > 0 ? YearInReviewStepsData(
                totalSteps: steps, recordedDays: 300, averageDailySteps: steps / 300,
                estimatedDistanceKm: Double(steps) * 0.00072,
                distanceComparison: .fullMarathons(count: 30), mostWalkedDay: nil
            ) : nil
            return YearInReviewAggregator.personality(
                schedule: schedule, habits: habits, diary: diary, places: places,
                steps: stepsData, sleep: nil
            )
        }

        // Busy schedule/task user with ordinary walking & spots should win Task Crusher, not Explorer.
        XCTAssertEqual(personalityKind(events: 277, tasks: 134, spots: 35, steps: 2_000_000).kind, .taskCrusher)

        // Consistent habit keeper with moderate spots & steps should win Habit Master.
        XCTAssertEqual(personalityKind(streak: 40, perfectDays: 60, spots: 35, steps: 1_800_000).kind, .habitMaster)

        // Regular journaler with moderate spots & steps should win Daily Writer.
        XCTAssertEqual(personalityKind(diaryDays: 110, chars: 25_000, spots: 35, steps: 1_800_000).kind, .storyteller)

        // Combined social tags (Friends + Family + Date) should let Social Connector win cleanly.
        XCTAssertEqual(
            personalityKind(spots: 30, steps: 1_500_000, socialTagCounts: [("友人", 10), ("家族", 8), ("デート", 6)]).kind,
            .socialConnector
        )

        // True all-rounder across 4 active pillars with close scores should earn Balanced All-Rounder.
        let balanced = personalityKind(
            events: 140, tasks: 55, streak: 22, perfectDays: 35,
            diaryDays: 50, chars: 15_000, spots: 38, steps: 2_000_000
        )
        XCTAssertEqual(balanced.kind, .balancedAllRounder)
        XCTAssertEqual(balanced.evidence.count, 3)
    }

    func testEnding_countsLettersAndProjectedAnniversariesAndFiltersShareOptions() throws {
        let day = date(2026, 6, 1)
        var input = fixture(reference: date(2026, 9, 1))
        let tag = EmotionTag(emoji: "☀️", name: "Joy", moodRange: 4...5)
        input.emotionTags = [tag]
        input.diaryEntries = [diary(day, "#Joy", mood: .high, locations: [location("Cafe")], photos: ["still.jpg"])]
        input.letters = [
            Letter(createdAt: day, deliveryDate: day, status: .opened, openedAt: day),
            Letter(createdAt: day, deliveryDate: day, status: .draft),
            Letter(createdAt: date(2025, 12, 1), deliveryDate: day, status: .opened, openedAt: day),
            Letter(createdAt: date(2026, 10, 1), deliveryDate: date(2027, 10, 1), status: .sealed)
        ]
        input.sharedLetters = [
            SharedLetter(id: "shared", senderId: "sender", senderEmoji: "", senderName: "Friend", content: "",
                         photoPaths: [], deliveredAt: day, openedAt: day)
        ]
        input.anniversaries = [
            Anniversary(title: "New year", targetDate: date(2020, 1, 1), type: .since, repeatsYearly: true),
            Anniversary(title: "Annual", targetDate: date(2021, 3, 14), type: .since, repeatsYearly: true),
            Anniversary(title: "Once", targetDate: date(2026, 7, 1), type: .countdown, repeatsYearly: false),
            Anniversary(title: "Future", targetDate: date(2027, 6, 1), type: .since, repeatsYearly: true),
            Anniversary(title: "Later this year", targetDate: date(2021, 10, 1), type: .since, repeatsYearly: true)
        ]
        let report = YearInReviewAggregator.build(input: input)
        guard case let .shareCard(share)? = report.slides.first(where: { $0.id == .shareCard }),
              case let .letterPrompt(data)? = report.slides.first(where: { $0.id == .letterPrompt }),
              case let .closing(closing)? = report.slides.last else { return XCTFail("Missing an ending slide") }
        XCTAssertEqual(data.year, 2026)
        XCTAssertEqual(data.nextYear, 2027)
        XCTAssertEqual(data.lettersWrittenCount, 1)
        XCTAssertEqual(data.lettersOpenedCount, 3)
        XCTAssertEqual(data.sharedLettersReceivedCount, 1)
        XCTAssertEqual(data.anniversariesCelebrated.map(\.title), ["Once", "Annual", "New year"])
        XCTAssertEqual(data.anniversariesCelebrated.map(\.yearsElapsed), [nil, 5, 6])
        XCTAssertEqual(data.anniversariesCelebrated.last?.date, date(2026, 1, 1))
        XCTAssertEqual(closing, YearInReviewClosingData(year: 2026, nextYear: 2027, activeDaysCount: 1))
        XCTAssertEqual(share.activeDaysCount, 1)
        XCTAssertEqual(share.diaryDaysCount, 1)
        XCTAssertEqual(share.uniqueSpotsCount, 1)
        XCTAssertEqual(share.miniGrassLevels, Array(repeating: 0, count: 12))
        XCTAssertEqual(share.topPlaceName, "Cafe")
        XCTAssertEqual(share.representativePhotoPath, "still.jpg")
        XCTAssertEqual(share.topEmotionTags.map(\.id), [tag.id])
        let defaultShare = share.applying(YearInReviewShareOptions())
        XCTAssertNil(defaultShare.topPlaceName)
        XCTAssertNil(defaultShare.representativePhotoPath)
        XCTAssertTrue(defaultShare.topEmotionTags.isEmpty)
        let optIn = YearInReviewShareOptions(includeTopPlaceName: true, includeRepresentativePhoto: true, includeEmotionTags: true)
        XCTAssertEqual(share.applying(optIn), share)
    }

    func testAvailableYears_checksResolvedRecurrenceAndCurrentYearCutoff() {
        let reference = date(2026, 6, 1)
        let canceledDay = date(2024, 12, 31, 10)
        var canceled = event("Canceled", canceledDay, canceledDay.addingTimeInterval(3600))
        canceled.recurrenceRule = EventRecurrenceRule(frequency: .daily, until: canceledDay, timeZoneIdentifier: "UTC")
        let crossYear = event("Spans years", date(2022, 12, 31, 22), date(2023, 1, 1, 5))
        let input = YearInReviewYearsInput(
            referenceDate: reference, calendar: calendar, localEvents: [canceled, crossYear],
            calendarExceptions: [CalendarEventException(seriesID: canceled.id, originalStartDate: canceledDay)],
            diaryEntries: [diary(date(2025, 5, 1)), diary(date(2026, 6, 2)), diary(date(2027, 1, 1))]
        )
        XCTAssertEqual(YearInReviewAggregator.availableYears(from: input), [2025, 2023, 2022])
        for year in 2021...2027 {
            XCTAssertEqual(YearInReviewAggregator.hasData(for: year, from: input), [2025, 2023, 2022].contains(year))
        }
    }

    func testHasData_matchesAvailableYearsForEachRecordType() {
        let day = date(2026, 4, 2)
        let reference = date(2026, 6, 1)
        let habit = makeHabit("Read", created: day, archived: date(2027, 1, 3))
        let plan = event("Plan", day, day.addingTimeInterval(3600))
        var health = HealthSummary(date: day)
        health.exerciseMinutes = 1
        let inputs = [
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, localEvents: [plan]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, externalEvents: [plan]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar,
                                   tasks: [Task(title: "Done", isCompleted: true, completedAt: day)]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar,
                                   habits: [habit], habitRecords: [completion(habit, day), completion(habit, date(2025, 7, 1))]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, diaryEntries: [diary(day)]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, healthSummaries: [health]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, letters: [
                Letter(createdAt: date(2025, 4, 1), deliveryDate: day, status: .draft),
                Letter(createdAt: day, deliveryDate: reference, status: .sealed)
            ]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, sharedLetters: [
                SharedLetter(id: "shared", senderId: "sender", senderEmoji: "", senderName: "Friend", content: "",
                             photoPaths: [], deliveredAt: day, openedAt: day)
            ]),
            YearInReviewYearsInput(referenceDate: reference, calendar: calendar, anniversaries: [
                Anniversary(title: "Once", targetDate: day, type: .since, repeatsYearly: false)
            ])
        ]
        for input in inputs {
            let years = YearInReviewAggregator.availableYears(from: input)
            XCTAssertEqual(years, [2026])
            for year in 2025...2027 {
                XCTAssertEqual(YearInReviewAggregator.hasData(for: year, from: input), years.contains(year))
            }
        }
    }

    @MainActor
    func testLetterPromptDelivery_usesSameDateAndYearAsEditorDefault() throws {
        let store = AppDataStore(container: PersistenceController(inMemory: true).container, startsBackgroundServices: false)
        let viewModel = YearInReviewViewModel(store: store)
        for (year, reference, expected) in [
            (2025, date(2026, 12, 4), date(2026, 12, 31, 9)),
            (2025, date(2026, 12, 31, 10), date(2027, 12, 31, 10)),
            (2026, date(2026, 12, 4), date(2027, 12, 1, 9))
        ] {
            var source = Calendar(identifier: .buddhist)
            source.timeZone = calendar.timeZone
            var input = fixture(reference: reference)
            input.year = year
            input.calendar = source
            input.diaryEntries = [diary(date(year, 1, 1))]
            let slides = YearInReviewAggregator.build(input: input).slides
            guard case let .letterPrompt(data)? = slides.first(where: { $0.id == .letterPrompt }) else {
                return XCTFail("Missing letter prompt")
            }
            let defaults = viewModel.defaultLetterDelivery(for: year, referenceDate: reference, calendar: source)
            XCTAssertEqual(defaults.deliveryDate, expected)
            XCTAssertEqual(data.letterDeliveryDate, defaults.deliveryDate)
            XCTAssertEqual(data.nextYear, defaults.targetYear)
            XCTAssertEqual(data.nextYear, calendar.component(.year, from: expected))
            XCTAssertEqual(viewModel.defaultLetterDeliveryDate(for: year, referenceDate: reference, calendar: source), expected)
        }
    }

    func testRangeHealthQueryWindow_normalizesBoundariesAcrossDaylightSaving() throws {
        var local = calendar
        local.timeZone = try XCTUnwrap(TimeZone(identifier: "America/Los_Angeles"))
        let start = try XCTUnwrap(local.date(from: DateComponents(year: 2026, month: 3, day: 7, hour: 15)))
        let end = try XCTUnwrap(local.date(from: DateComponents(year: 2026, month: 3, day: 10, hour: 15)))
        let window = try XCTUnwrap(HealthQueryWindow(start: start, endExclusive: end, calendar: local))
        XCTAssertEqual(window.start, local.startOfDay(for: start))
        XCTAssertEqual(window.endExclusive, local.startOfDay(for: end))
        XCTAssertEqual(window.summaryDays.map { local.component(.day, from: $0) }, [7, 8, 9])
        XCTAssertEqual(window.summaryDays[2].timeIntervalSince(window.summaryDays[1]), 23 * 3600)
        XCTAssertNil(HealthQueryWindow(start: end, endExclusive: start, calendar: local))
        XCTAssertNil(HealthQueryWindow(start: start, endExclusive: start.addingTimeInterval(1), calendar: local))
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    private func fixture(reference: Date? = nil) -> YearInReviewInput {
        YearInReviewInput(year: 2026, referenceDate: reference ?? date(2026, 12, 31), calendar: calendar,
                          locale: Locale(identifier: "en_US"))
    }

    private func event(_ title: String, _ start: Date, _ end: Date, category: String = "Work", allDay: Bool = false) -> CalendarEvent {
        CalendarEvent(title: title, startDate: start, endDate: end, calendarName: category, isAllDay: allDay)
    }

    private func makeHabit(_ title: String, schedule: HabitSchedule = .daily, created: Date, archived: Date? = nil) -> Habit {
        Habit(title: title, iconName: "book", colorHex: "#112233", schedule: schedule,
              isArchived: archived != nil, createdAt: created, archivedAt: archived)
    }

    private func completion(_ habit: Habit, _ day: Date) -> HabitRecord {
        HabitRecord(habitID: habit.id, date: day, isCompleted: true)
    }

    private func diary(
        _ day: Date, _ text: String = "", mood: MoodLevel? = nil, condition: Int? = nil,
        locations: [DiaryLocation] = [], photos: [String] = [], favorite: String? = nil
    ) -> DiaryEntry {
        DiaryEntry(date: day, text: text, mood: mood, conditionScore: condition,
                   locations: locations, photoPaths: photos, favoritePhotoPath: favorite)
    }

    private func location(_ name: String, lat: Double = 35, tags: [String] = [], photos: [String] = []) -> DiaryLocation {
        DiaryLocation(name: name, address: nil, latitude: lat, longitude: 139, mapItemURL: nil, photoPaths: photos, visitTags: tags)
    }

    private func stepsData(_ report: YearInReviewReport) -> YearInReviewStepsData? {
        for case let .stepsHighlight(data) in report.slides { return data }
        return nil
    }

    private func sleepData(_ report: YearInReviewReport) -> YearInReviewSleepFitnessData? {
        for case let .sleepAndFitness(data) in report.slides { return data }
        return nil
    }

    private func footprintData(_ report: YearInReviewReport) -> YearInReviewFootprintData? {
        for case let .footprintMap(data) in report.slides { return data }
        return nil
    }

    private func fitnessDay(_ day: Date) -> HealthSummary {
        var health = HealthSummary(date: day)
        health.activeEnergy = 500
        health.activeEnergyGoal = 400
        health.moveMinutes = 25
        health.moveMinutesGoal = 20
        health.exerciseMinutes = 30
        health.exerciseMinutesGoal = 30
        health.standHours = 10
        health.standHoursGoal = 10
        return health
    }
}
