#if DEBUG && targetEnvironment(simulator)
import SwiftData
import UIKit
import XCTest
@testable import lifelify

@MainActor
final class SimulatorYearInReviewDemoSeedingTests: XCTestCase {
    private let year = 2026
    private let calendar = YearInReviewPeriod.civilCalendar()
    private var today: Date { date(12, 4) }

    func testSeeding_requiresDedicatedDemoStoreAndMode() throws {
        for (filename, isDemoMode) in [("default.store", true), ("simulator-demo.store", false)] {
            try withStore(filename: filename) { store, defaults in
                XCTAssertFalse(try store.seedSimulatorYearInReviewDemoDataIfNeeded(
                    today: today, defaults: defaults, isDemoMode: isDemoMode
                ))
                XCTAssertTrue(store.calendarEvents.isEmpty)
                XCTAssertTrue(store.diaryEntries.isEmpty)
                XCTAssertTrue(store.healthSummaries.isEmpty)
                XCTAssertFalse(store.modelContext.hasChanges)
                XCTAssertNil(defaults.object(forKey: "simulatorDemo.yearInReview.seededDay.v1"))
            }
        }
    }

    func testFourSeeders_populateAllSlidesAndBothYears() throws {
        try withStore { store, defaults in
            XCTAssertTrue(try store.seedSimulatorReviewMapDataIfNeeded(today: today, defaults: defaults, isDemoMode: true))
            XCTAssertTrue(try store.seedSupplementalSimulatorDemoDataIfNeeded(referenceDate: today, isDemoMode: true))
            XCTAssertTrue(try store.seedSimulatorScheduleDataIfNeeded(today: today, defaults: defaults, isDemoMode: true))
            XCTAssertEqual(store.diaryEntries.count, 6)
            XCTAssertEqual(store.healthSummaries.count, 7)
            XCTAssertEqual(store.tasks.count, 4)
            XCTAssertEqual(store.calendarEvents.count, 15)

            XCTAssertTrue(try store.seedSimulatorYearInReviewDemoDataIfNeeded(today: today, defaults: defaults, isDemoMode: true))
            let result = report(year: year, store: store)
            XCTAssertEqual(result.slides.map(\.id), [
                .cover, .scheduleAndTasks, .busiestWeek, .habits, .diaryAndEmotions, .moodWave, .photoFilmRoll,
                .footprintMap, .homePlaces, .stepsHighlight, .mostWalkedDay, .sleepAndFitness,
                .personality, .shareCard, .letterPrompt, .closing
            ])
            XCTAssertEqual(result.slides.count, 16)
            XCTAssertEqual(result.activeDaysCount, calendar.ordinality(of: .day, in: .year, for: today))
            let diaryDays = store.diaryEntries.map { YearInReviewAggregator.diaryDay($0, calendar: calendar) }
            XCTAssertEqual(Set(diaryDays).count, diaryDays.count)
            XCTAssertEqual(Set(store.healthSummaries.map(\.date)).count, store.healthSummaries.count)
            let photoPaths = Set(store.diaryEntries.compactMap(\.favoritePhotoPath))
            XCTAssertEqual(photoPaths.count, 9)
            for path in photoPaths {
                let original = try XCTUnwrap(UIImage(contentsOfFile: PhotoStorage.localFileURL(for: path).path)?.cgImage)
                let thumbnail = try XCTUnwrap(UIImage(contentsOfFile: PhotoStorage.thumbnailFileURL(for: path).path)?.cgImage)
                XCTAssertEqual(original.width, 900)
                XCTAssertEqual(original.height, 900)
                XCTAssertEqual(max(thumbnail.width, thumbnail.height), DiaryPhotoFiles.thumbnailPixelSize)
            }
            try assertScheduleAndHabits(in: result)
            try assertHighlights(in: result)
            try assertPlacesAndShareCard(in: result, expectedPhotoPaths: photoPaths)

            let years = YearInReviewDataLoader().availableYears(store: store, referenceDate: today, calendar: calendar)
            XCTAssertTrue(years.contains(year))
            XCTAssertTrue(years.contains(year - 1))
            let previous = report(year: year - 1, store: store)
            XCTAssertLessThan(previous.activeDaysCount, result.activeDaysCount)
            guard case .scheduleAndTasks(let schedule)? = previous.slides.first(where: { $0.id == .scheduleAndTasks }) else {
                return XCTFail("Missing the previous year's schedule")
            }
            XCTAssertEqual(schedule.totalEvents, 12)
            XCTAssertEqual(schedule.completedTasksCount, 10)
        }
    }

    func testRepeatedSeeding_preservesEditedRowsExistingDaysAndPhotoFiles() throws {
        try withStore { store, defaults in
            // Existing user records can claim a diary or health date before a fixture is installed.
            let customDiary = DiaryEntry(date: date(1, 6), text: "自分で書いた日記")
            var customHealth = HealthSummary(date: date(1, 8))
            customHealth.steps = 765
            store.modelContext.insert(SDDiaryEntry(domain: customDiary))
            store.modelContext.insert(SDHealthSummary(domain: customHealth))
            try store.modelContext.save()

            XCTAssertTrue(try store.seedSimulatorYearInReviewDemoDataIfNeeded(today: today, defaults: defaults, isDemoMode: true))
            let originalDiaries = Set(store.diaryEntries)
            let originalHealth = Set(store.healthSummaries)
            let originalTaskCount = store.tasks.count
            let originalEventCount = store.calendarEvents.count
            let originalHabitRecordCount = store.habitRecords.count
            let photo = SimulatorYearInReviewDemoPhoto(year: year, scene: .sunrise)
            let file = PhotoStorage.localFileURL(for: photo.path)
            let thumbnail = PhotoStorage.thumbnailFileURL(for: photo.path)
            let originalDate = try modificationDate(of: file)
            let thumbnailDate = try modificationDate(of: thumbnail)

            XCTAssertFalse(try store.seedSimulatorYearInReviewDemoDataIfNeeded(today: today, defaults: defaults, isDemoMode: true))
            XCTAssertFalse(store.modelContext.hasChanges)
            XCTAssertEqual(Set(store.diaryEntries), originalDiaries)
            XCTAssertEqual(Set(store.healthSummaries), originalHealth)
            XCTAssertEqual(store.tasks.count, originalTaskCount)
            XCTAssertEqual(store.calendarEvents.count, originalEventCount)
            XCTAssertEqual(store.habitRecords.count, originalHabitRecordCount)
            XCTAssertEqual(store.diaryEntries.filter { $0.date == customDiary.date }, [customDiary])
            XCTAssertEqual(store.healthSummaries.filter { $0.date == customHealth.date }, [customHealth])

            let fixture = try XCTUnwrap(try store.modelContext.fetch(FetchDescriptor<SDDiaryEntry>()).first {
                $0.date == date(10, 18)
            })
            fixture.text = "写真につけた説明を編集"
            try store.modelContext.save()
            let nextDay = date(12, 5)
            XCTAssertTrue(try store.seedSimulatorYearInReviewDemoDataIfNeeded(today: nextDay, defaults: defaults, isDemoMode: true))
            XCTAssertEqual(store.diaryEntries.first { $0.id == fixture.id }?.text, "写真につけた説明を編集")
            XCTAssertEqual(store.habitRecords.count, originalHabitRecordCount + 1)
            XCTAssertEqual(try modificationDate(of: file), originalDate)
            XCTAssertEqual(try modificationDate(of: thumbnail), thumbnailDate)
        }
    }

    func testDisplayedPins_keepTheHighlightsAndMonthlyProgressionWithinTheLimit() throws {
        var pins: [YearInReviewFootprintPin] = []
        for index in 0..<1_000 {
            let month = index % 12 + 1
            let visitCount = index < 3 ? 20 - index : 1
            pins.append(YearInReviewFootprintPin(
                id: String(format: "%04d", index), name: "行き先 \(index)",
                latitude: 25 + Double(index) / 100, longitude: 138,
                firstVisitMonth: month, firstVisitDate: today, visitMonths: [month], visitCount: visitCount,
                primaryTagName: nil, primaryTagColorHex: nil
            ))
        }
        let remote = try XCTUnwrap(pins.last)
        let farthest = YearInReviewFarthestSpot(name: remote.name, distanceKm: 2_100, visitDate: today,
                                               latitude: remote.latitude, longitude: remote.longitude)
        let displayed = YearInReviewFootprintMapSlideView.displayedPins(from: pins, farthestSpot: farthest)
        XCTAssertEqual(displayed.count, 120)
        XCTAssertEqual(Set(displayed.map(\.id)).count, displayed.count)
        XCTAssertTrue(displayed.contains(remote))
        XCTAssertTrue(pins.prefix(3).allSatisfy { displayed.contains($0) })
        for month in 1...12 {
            XCTAssertGreaterThanOrEqual(displayed.count { $0.firstVisitMonth == month }, 4)
        }
        let sparse = Array(pins.prefix(12))
        XCTAssertEqual(YearInReviewFootprintMapSlideView.displayedPins(from: sparse, farthestSpot: nil), sparse)
        XCTAssertEqual(YearInReviewFootprintMapSlideView.displayedPins(from: pins, farthestSpot: farthest, limit: 1), [remote])
    }

    func testDecemberFilmRoll_usesADecemberTileWhenTheDayIsOutsideTheRollingMap() {
        let fixtures = SimulatorYearInReviewDemoFixtures(today: date(12, 7), calendar: calendar)
        let snapshot = fixtures.snapshot(includePreviousYear: false)
        XCTAssertEqual(snapshot.photos.count, 9)
        XCTAssertEqual(snapshot.diaries.count { $0.favoritePhotoPath != nil }, 9)
        XCTAssertNotNil(snapshot.diaries.first { $0.date == date(12, 1) }?.favoritePhotoPath)
        XCTAssertNil(snapshot.diaries.first { $0.date == date(11, 26) }?.favoritePhotoPath)
    }

    private func assertScheduleAndHabits(in report: YearInReviewReport) throws {
        guard case .scheduleAndTasks(let schedule)? = report.slides.first(where: { $0.id == .scheduleAndTasks }),
              case .habits(let habits)? = report.slides.first(where: { $0.id == .habits }) else {
            return XCTFail("Missing the schedule or habits")
        }
        XCTAssertTrue((160...205).contains(schedule.totalEvents))
        XCTAssertTrue((85...100).contains(schedule.completedTasksCount))
        XCTAssertEqual(schedule.highPriorityCompletedCount, 25)
        XCTAssertTrue((0.83...0.92).contains(try XCTUnwrap(schedule.onTimeCompletionRate)))
        XCTAssertEqual(schedule.categoryBreakdown.count, 5)
        let week = try XCTUnwrap(schedule.busiestWeek)
        XCTAssertEqual(report.slides.first(where: { $0.id == .busiestWeek }), .busiestWeek(week))
        XCTAssertEqual(calendar.component(.month, from: week.weekStart), 10)
        XCTAssertTrue((12...15).contains(week.eventCount))
        XCTAssertEqual(week.scheduledHours, 22, accuracy: 2)
        XCTAssertEqual(week.completedTasksCount, 7)
        XCTAssertNotNil(week.averageSleepHours)
        XCTAssertNotNil(week.averageMood)
        XCTAssertNotNil(week.habitCompletionRate)

        XCTAssertEqual(habits.mvpHabit?.title, "朝のストレッチ")
        XCTAssertEqual(habits.mvpHabit?.longestStreak, 32)
        XCTAssertEqual(habits.strongestWeekday?.weekday, .wednesday)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(habits.overallCompletionRate), 0.74)
        XCTAssertGreaterThanOrEqual(habits.perfectDaysCount, 45)
        XCTAssertTrue(Set(habits.grassDays.map(\.level)).isSuperset(of: [0, 2, 3, 4]))
    }

    private func assertHighlights(in report: YearInReviewReport) throws {
        guard case .diaryAndEmotions(let diary)? = report.slides.first(where: { $0.id == .diaryAndEmotions }),
              case .moodWave(let mood)? = report.slides.first(where: { $0.id == .moodWave }),
              case .photoFilmRoll(let filmRoll)? = report.slides.first(where: { $0.id == .photoFilmRoll }),
              case .stepsHighlight(let steps)? = report.slides.first(where: { $0.id == .stepsHighlight }),
              case .sleepAndFitness(let sleep)? = report.slides.first(where: { $0.id == .sleepAndFitness }) else {
            return XCTFail("Missing diary, photos or health highlights")
        }
        XCTAssertTrue((90...110).contains(diary.entriesCount))
        XCTAssertTrue((14...16).contains(diary.longestWritingStreak))
        XCTAssertTrue((18_000...25_000).contains(diary.totalCharacters))
        XCTAssertGreaterThan(try XCTUnwrap(diary.longestEntryDay?.characterCount), 600)
        XCTAssertEqual(diary.topEmotionTags.map(\.name), ["楽しい", "充実", "穏やか"])
        XCTAssertEqual(diary.topEmotionTags.map(\.count), [23, 18, 13])
        XCTAssertTrue(mood.monthlyAverages.allSatisfy { $0.entryCount > 0 })
        XCTAssertEqual(mood.brightestDay?.date, date(10, 18))
        XCTAssertNotNil(mood.brightestDay?.photoPath)
        XCTAssertEqual(mood.brightestDay?.locationNames, ["荒川河川敷・戸田橋"])

        XCTAssertEqual(filmRoll.totalPhotoCount, 9)
        XCTAssertEqual(filmRoll.months.count, 12)
        for tile in filmRoll.months where [2, 6, 9].contains(tile.month) {
            XCTAssertNil(tile.representativeMediaPath)
            XCTAssertNotNil(tile.fallbackMood)
        }
        for path in filmRoll.months.compactMap(\.representativeMediaPath) {
            XCTAssertTrue(PhotoStorage.fileExists(for: path))
            XCTAssertTrue(FileManager.default.fileExists(atPath: PhotoStorage.thumbnailFileURL(for: path).path))
        }

        XCTAssertGreaterThan(steps.totalSteps, 2_500_000)
        let walked = try XCTUnwrap(steps.mostWalkedDay)
        XCTAssertEqual(report.slides.first(where: { $0.id == .mostWalkedDay }), .mostWalkedDay(walked))
        XCTAssertEqual(walked.date, date(11, 3))
        XCTAssertEqual(walked.steps, 26_420)
        XCTAssertEqual(walked.locationNames, ["嵐山・竹林の小径", "清水寺"])
        XCTAssertEqual(walked.mood, .veryHigh)
        XCTAssertTrue(try XCTUnwrap(walked.diarySnippet).hasPrefix("朝の嵐山"))
        XCTAssertTrue(PhotoStorage.fileExists(for: try XCTUnwrap(walked.photoPath)))
        XCTAssertEqual(sleep.bestSleepDay?.deepSleepMinutes, 140)
        let bedtime = try XCTUnwrap(sleep.latestBedtimeDay?.bedtime)
        XCTAssertEqual(calendar.component(.hour, from: bedtime), 2)
        XCTAssertEqual(calendar.component(.minute, from: bedtime), 35)
        XCTAssertTrue((80...100).contains(try XCTUnwrap(sleep.allThreeRingsClosedDays)))
    }

    private func assertPlacesAndShareCard(in report: YearInReviewReport, expectedPhotoPaths: Set<String>) throws {
        guard case .cover(let cover)? = report.slides.first,
              case .photoFilmRoll(let filmRoll)? = report.slides.first(where: { $0.id == .photoFilmRoll }),
              case .footprintMap(let map)? = report.slides.first(where: { $0.id == .footprintMap }),
              case .homePlaces(let home)? = report.slides.first(where: { $0.id == .homePlaces }),
              case .shareCard(let summary)? = report.slides.first(where: { $0.id == .shareCard }),
              case .letterPrompt(let letter)? = report.slides.first(where: { $0.id == .letterPrompt }),
              case .closing(let closing)? = report.slides.last else {
            return XCTFail("Missing cover, photos, places or an ending slide")
        }
        XCTAssertEqual(cover.highlights, [
            .events(summary.totalEvents), .tasks(summary.completedTasksCount), .habits(summary.habitCompletionsCount),
            .diaryDays(summary.diaryDaysCount), .photos(filmRoll.totalMediaCount), .spots(map.uniqueSpotCount),
            .steps(try XCTUnwrap(summary.totalSteps))
        ])
        XCTAssertTrue(cover.highlights.allSatisfy { $0.count > 0 })
        XCTAssertGreaterThan(map.uniqueSpotCount, 1_000)
        XCTAssertEqual(map.monthlyCumulativeCounts.last, map.uniqueSpotCount)
        XCTAssertTrue(zip(map.monthlyCumulativeCounts, map.monthlyCumulativeCounts.dropFirst()).allSatisfy { $0 < $1 })
        XCTAssertTrue(map.monthlyPins.allSatisfy { calendar.startOfDay(for: $0.firstVisitDate) == $0.firstVisitDate })
        XCTAssertTrue(zip(map.monthlyPins, map.monthlyPins.dropFirst()).allSatisfy { earlier, later in
            (earlier.firstVisitDate, -earlier.visitCount, earlier.name, earlier.id)
                < (later.firstVisitDate, -later.visitCount, later.name, later.id)
        })
        XCTAssertEqual(map.farthestSpot?.name, "台北・九份")
        XCTAssertEqual(home.topPlaces.map(\.name), ["ブルーボトルコーヒー 渋谷", "代々木公園", "丸の内ワークラウンジ"])
        XCTAssertEqual(home.topPlaces.map(\.visitCount), [18, 13, 10])
        XCTAssertEqual(letter.lettersWrittenCount, 2)
        XCTAssertEqual(letter.lettersOpenedCount, 1)
        let titles = Set(letter.anniversariesCelebrated.map(\.title))
        XCTAssertTrue(titles.isSuperset(of: ["ハーフマラソン完走", "写真日記スタート"]))
        XCTAssertTrue(titles.contains(String(localized: "Started Bullet Journal")))
        XCTAssertEqual(closing.year, report.year)
        XCTAssertEqual(closing.nextYear, letter.nextYear)
        XCTAssertEqual(closing.activeDaysCount, report.activeDaysCount)
        XCTAssertEqual(summary.personality.symbolName, summary.personality.kind.symbolName)
        XCTAssertEqual(summary.topPlaceName, home.topPlaces.first?.name)
        XCTAssertNil(summary.applying(YearInReviewShareOptions()).topPlaceName)
        let candidates = summary.photoCandidates.map(\.path)
        let defaultPhoto = try XCTUnwrap(summary.representativePhotoPath)
        let monthlyPhotos = filmRoll.months.filter { !$0.isVideo }.compactMap(\.representativeMediaPath)
        let prioritizedPaths = [defaultPhoto] + monthlyPhotos.filter { $0 != defaultPhoto }
        XCTAssertEqual(Array(candidates.prefix(prioritizedPaths.count)), prioritizedPaths)
        XCTAssertEqual(Set(candidates), expectedPhotoPaths)
        XCTAssertEqual(candidates.count, expectedPhotoPaths.count)
        XCTAssertTrue(candidates.allSatisfy { !DiaryPhotoFiles.isVideo(at: $0) && PhotoStorage.fileExists(for: $0) })
        let selectedPhoto = try XCTUnwrap(candidates.last)
        let shared = summary.applying(YearInReviewShareOptions(
            includeTopPlaceName: true, includeRepresentativePhoto: true, includeEmotionTags: true,
            selectedPhotoPath: selectedPhoto
        ))
        XCTAssertEqual(shared.topPlaceName, home.topPlaces.first?.name)
        XCTAssertEqual(shared.topEmotionTags.count, 3)
        XCTAssertEqual(shared.representativePhotoPath, selectedPhoto)
        XCTAssertFalse(shared.representativePhotoIsVideo)
    }

    private func report(year: Int, store: AppDataStore) -> YearInReviewReport {
        var input = YearInReviewInput(year: year, referenceDate: today, calendar: calendar, locale: Locale(identifier: "ja_JP"))
        input.localEvents = store.calendarEvents
        input.tasks = store.tasks
        input.habits = store.habits
        input.habitRecords = store.habitRecords
        input.diaryEntries = store.diaryEntries
        input.emotionTags = EmotionTagManager.defaultTags
        input.healthSummaries = store.healthSummaries
        input.letters = store.letters
        input.anniversaries = store.anniversaries
        return YearInReviewAggregator.build(input: input)
    }

    private func date(_ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    private func modificationDate(of file: URL) throws -> Date {
        try XCTUnwrap(file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate)
    }

    private func withStore(
        filename: String = "simulator-demo.store", operation: (AppDataStore, UserDefaults) throws -> Void
    ) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let suite = "SimulatorYearInReviewDemoSeedingTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer {
            defaults.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: directory)
        }
        let schema = Schema([
            SDTask.self, SDDiaryEntry.self, SDHabit.self, SDHabitRecord.self, SDAnniversary.self,
            SDHealthSummary.self, SDCalendarEvent.self, SDMemoPad.self, SDAppState.self,
            SDLetter.self, SDSharedLetter.self, SDShoppingItem.self, SDShoppingPlace.self, SDCalendarEventException.self
        ])
        let configuration = ModelConfiguration(schema: schema, url: directory.appendingPathComponent(filename),
                                               cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        try operation(AppDataStore(container: container, startsBackgroundServices: false), defaults)
    }
}
#endif
