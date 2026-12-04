import Combine
import EventKit
import Foundation
import os
import XCTest
@testable import lifelify

@MainActor
final class YearInReviewDataLoaderTests: XCTestCase {
    func testLoadReport_startsBothIntegrationsBeforeEitherReturns() async {
        let store = makeStore()
        let eventStore = EKEventStore()
        let event = makeEvent(eventStore: eventStore, date: date(2026, 2, 1))
        var summary = HealthSummary(date: date(2026, 3, 1))
        summary.steps = 1234
        let healthStarted = expectation(description: "HealthKit started")
        let calendarStarted = expectation(description: "EventKit started")
        let healthGate = AsyncStream<Void>.makeStream()
        let calendarGate = AsyncStream<Void>.makeStream()
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { .fullAccess },
            fetchCalendarEvents: { _, _ in
                XCTAssertTrue(store.hasLoadedAppState)
                calendarStarted.fulfill()
                var iterator = calendarGate.stream.makeAsyncIterator()
                _ = await iterator.next()
                return [event]
            },
            hasRequestedHealthAuthorization: { true },
            fetchHealthData: { _, _, _ in
                healthStarted.fulfill()
                var iterator = healthGate.stream.makeAsyncIterator()
                _ = await iterator.next()
                return [summary]
            }
        )

        let worker = _Concurrency.Task { await loadReport(loader, store: store) }
        await fulfillment(of: [healthStarted, calendarStarted], timeout: 5)
        healthGate.continuation.finish()
        calendarGate.continuation.finish()
        let report = await worker.value
        guard case let .cover(cover)? = report.slides.first else { return XCTFail("Missing cover") }
        XCTAssertEqual(cover.highlights, [.events(1), .steps(1234)])
    }

    func testLoadReport_cancelsBothActiveIntegrationFetches() async {
        let store = makeStore()
        let healthStarted = expectation(description: "HealthKit started")
        let calendarStarted = expectation(description: "EventKit started")
        let healthCancelled = expectation(description: "HealthKit cancelled")
        let calendarCancelled = expectation(description: "EventKit cancelled")
        let healthGate = AsyncStream<Void>.makeStream()
        let calendarGate = AsyncStream<Void>.makeStream()
        let eventStore = EKEventStore()
        let event = makeEvent(eventStore: eventStore, date: date(2026, 2, 1))
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { .fullAccess },
            fetchCalendarEvents: { _, _ in
                calendarStarted.fulfill()
                var iterator = calendarGate.stream.makeAsyncIterator()
                _ = await iterator.next()
                if _Concurrency.Task.isCancelled { calendarCancelled.fulfill() }
                return [event]
            },
            hasRequestedHealthAuthorization: { true },
            fetchHealthData: { _, _, _ in
                healthStarted.fulfill()
                var iterator = healthGate.stream.makeAsyncIterator()
                _ = await iterator.next()
                if _Concurrency.Task.isCancelled { healthCancelled.fulfill() }
                return []
            }
        )

        let worker = _Concurrency.Task { await loadReport(loader, store: store) }
        await fulfillment(of: [healthStarted, calendarStarted], timeout: 5)
        worker.cancel()
        await fulfillment(of: [healthCancelled, calendarCancelled], timeout: 5)
        healthGate.continuation.finish()
        calendarGate.continuation.finish()
        let report = await worker.value
        XCTAssertTrue(report.slides.isEmpty)
    }

    func testEventSnapshots_cancellationReleasesCallerDuringEventKitRead() async {
        let queryStarted = expectation(description: "Synchronous query started")
        let callerReturned = expectation(description: "Cancelled caller returned before the query ended")
        let releaseQuery = DispatchSemaphore(value: 0)
        let query = CalendarEventQuery { _, _ in
            XCTAssertFalse(Thread.isMainThread)
            queryStarted.fulfill()
            _ = releaseQuery.wait(timeout: .now() + 10)
            return []
        }
        let start = date(2026, 1, 1)
        let end = date(2027, 1, 1)
        let worker = _Concurrency.Task {
            let events = await query.fetchEventSnapshots(from: start, to: end)
            callerReturned.fulfill()
            return events
        }

        await fulfillment(of: [queryStarted], timeout: 5)
        worker.cancel()
        await fulfillment(of: [callerReturned], timeout: 2)
        releaseQuery.signal()
        let events = await worker.value
        XCTAssertTrue(events.isEmpty)
    }

    func testRevokedCalendarAccess_dropsCachedEventsFromEveryEntryPoint() async {
        let store = makeStore()
        let start = date(2026, 5, 1)
        store.externalCalendarEvents = [
            CalendarEvent(title: "Cached event", startDate: start, endDate: start.addingTimeInterval(3600), calendarName: "Work")
        ]
        var status = EKAuthorizationStatus.fullAccess
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { status },
            fetchCalendarEvents: { _, _ in XCTFail("Unexpected live query"); return [] },
            hasRequestedHealthAuthorization: { false }
        )
        XCTAssertEqual(loader.availableYears(store: store, referenceDate: reference, calendar: calendar), [2026])
        let hasCachedData = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: calendar)
        XCTAssertTrue(hasCachedData)

        for deniedStatus in [EKAuthorizationStatus.denied, .restricted, .writeOnly, .notDetermined] {
            status = deniedStatus
            XCTAssertTrue(loader.availableYears(store: store, referenceDate: reference, calendar: calendar).isEmpty)
            let hasData = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: calendar)
            XCTAssertFalse(hasData, "\(deniedStatus)")
            let report = await loadReport(loader, store: store)
            XCTAssertFalse(report.hasAnyData, "\(deniedStatus)")
        }
        XCTAssertEqual(store.externalCalendarEvents.count, 1)
    }

    func testUnloadedAppState_blocksLiveMappingUntilAReadSucceeds() async {
        let store = makeStore()
        let eventStore = EKEventStore()
        let hidden = makeEvent(eventStore: eventStore, date: date(2026, 2, 1))
        let hiddenLink = CalendarCategoryLink(
            calendarIdentifier: hidden.calendar.calendarIdentifier, calendarTitle: "Private", categoryId: nil, colorHex: nil
        )
        let appStateRead = AppStateRead()
        var attempts = 0
        var fetches = 0
        XCTAssertFalse(store.loadAppState(fetch: { throw FixtureError.unavailable }))
        XCTAssertTrue(store.appState.calendarCategoryLinks.isEmpty)
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { .fullAccess },
            loadCalendarAppState: { store in
                attempts += 1
                guard appStateRead.canLoad else { return store.loadAppState(fetch: { throw FixtureError.unavailable }) }
                return store.loadAppState(fetch: { [SDAppState(calendarCategoryLinks: [hiddenLink])] })
            },
            fetchCalendarEvents: { _, _ in
                fetches += 1
                XCTAssertTrue(store.hasLoadedAppState)
                return [hidden]
            },
            hasRequestedHealthAuthorization: { false }
        )

        let initialReport = await loadReport(loader, store: store)
        XCTAssertFalse(initialReport.hasAnyData)
        let initialProbe = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: calendar)
        XCTAssertFalse(initialProbe)
        XCTAssertEqual(attempts, 2)
        XCTAssertEqual(fetches, 0)

        appStateRead.canLoad = true
        let loadedReport = await loadReport(loader, store: store)
        XCTAssertFalse(loadedReport.hasAnyData)
        XCTAssertEqual(attempts, 3)
        XCTAssertEqual(fetches, 1)
        let loadedProbe = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: calendar)
        XCTAssertFalse(loadedProbe)
        XCTAssertEqual(fetches, 2)
    }

    func testSeasonalProbe_findsOnlyTargetYearsLiveEventsAndInvalidatesOnVisibilityChange() async {
        let store = makeStore()
        let eventStore = EKEventStore()
        let event = makeEvent(eventStore: eventStore, date: date(2026, 2, 1))
        let localCacheRange = ExternalCalendarSyncPolicy.desiredRange(for: reference, calendar: calendar)
        XCTAssertLessThan(event.startDate, localCacheRange.start)
        var fetches = 0
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { .fullAccess },
            fetchCalendarEvents: { start, end in
                XCTAssertEqual(start, self.date(2026, 1, 1))
                XCTAssertEqual(end, self.date(2026, 12, 5))
                fetches += 1
                return [event]
            },
            hasRequestedHealthAuthorization: { false }
        )
        XCTAssertTrue(loader.availableYears(store: store, referenceDate: reference, calendar: calendar).isEmpty)
        for _ in 0..<2 {
            let found = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: calendar)
            XCTAssertTrue(found)
        }
        XCTAssertEqual(fetches, 1)

        store.appState.calendarCategoryLinks = [
            CalendarCategoryLink(calendarIdentifier: event.calendar.calendarIdentifier,
                                 calendarTitle: "Hidden", categoryId: nil, colorHex: nil)
        ]
        for _ in 0..<2 {
            let found = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: calendar)
            XCTAssertFalse(found)
        }
        XCTAssertEqual(fetches, 2)
    }

    func testSeasonalProbe_findsHealthOnlyWithinTheYearAndReusesResult() async {
        let store = makeStore()
        var queries = 0
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { .denied },
            hasRequestedHealthAuthorization: { true },
            fetchHealthData: { start, end, calendar in
                queries += 1
                XCTAssertEqual(start, self.date(2026, 1, 1))
                XCTAssertEqual(end, self.date(2026, 12, 5))
                XCTAssertEqual(calendar.identifier, .gregorian)
                var exercise = HealthSummary(date: self.date(2026, 3, 1))
                exercise.exerciseMinutes = 45
                return [HealthSummary(date: self.date(2026, 1, 1)), exercise]
            }
        )
        var source = Calendar(identifier: .japanese)
        source.timeZone = calendar.timeZone
        for _ in 0..<2 {
            let found = await loader.hasYearData(2026, store: store, referenceDate: reference, calendar: source)
            XCTAssertTrue(found)
        }
        XCTAssertEqual(queries, 1)
    }

    func testTodayBanner_observesReviewDataAndPersistsDismissal() async throws {
        let store = makeStore()
        let suite = "YearInReviewDataLoaderTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let dismissals = YearInReviewBannerStore(defaults: defaults)
        let checkedEmptyStore = expectation(description: "Checks live integrations after finding no saved data")
        let loader = YearInReviewDataLoader(
            calendarAuthorizationStatus: { .denied },
            hasRequestedHealthAuthorization: {
                checkedEmptyStore.fulfill()
                return false
            }
        )
        let model = TodayViewModel(store: store, date: reference, reviewLoader: loader, reviewBannerStore: dismissals)
        let appeared = expectation(description: "Shows the banner when a qualifying letter is added")
        let observer = model.$seasonalReviewBannerYear
            .filter { $0 == 2026 }
            .first()
            .sink { _ in appeared.fulfill() }
        defer { observer.cancel() }

        model.refreshSeasonalReviewBanner()
        await fulfillment(of: [checkedEmptyStore], timeout: 5)
        XCTAssertNil(model.seasonalReviewBannerYear)
        let written = date(2026, 1, 5)
        store.letters = [Letter(createdAt: written, deliveryDate: reference, status: .sealed)]
        await fulfillment(of: [appeared], timeout: 5)
        XCTAssertEqual(model.seasonalReviewBannerYear, 2026)
        model.dismissSeasonalReviewBanner()
        XCTAssertNil(model.seasonalReviewBannerYear)
        XCTAssertTrue(dismissals.isDismissed(year: 2026))
    }

    func testStoppableQuery_preCancelledDoesNotCreateOrExecuteQuery() async {
        let fixture = QueryFixture()
        let worker = _Concurrency.Task.detached {
            withUnsafeCurrentTask { $0?.cancel() }
            return await fixture.run()
        }
        let result = await worker.value
        XCTAssertEqual(result, -1)
        XCTAssertEqual(fixture.counts.created, 0)
        XCTAssertEqual(fixture.counts.started, 0)
        XCTAssertEqual(fixture.counts.stopped, 0)
    }

    func testStoppableQuery_cancellationStopsRunningQueryAndIgnoresLateCallback() async {
        let fixture = QueryFixture()
        let worker = _Concurrency.Task.detached { await fixture.run() }
        for await _ in fixture.started { break }
        worker.cancel()
        let result = await worker.value
        fixture.complete()
        fixture.complete()
        XCTAssertEqual(result, -1)
        XCTAssertEqual(fixture.counts.started, 1)
        XCTAssertEqual(fixture.counts.stopped, 1)
    }

    func testStoppableQuery_callbackAndCancellationCanRace() async {
        for _ in 0..<32 {
            let fixture = QueryFixture()
            let worker = _Concurrency.Task.detached { await fixture.run() }
            for await _ in fixture.started { break }
            DispatchQueue.concurrentPerform(iterations: 2) { index in
                if index == 0 {
                    fixture.complete()
                } else {
                    worker.cancel()
                }
            }
            let result = await worker.value
            XCTAssertTrue(result == -1 || result == 42)
            XCTAssertEqual(fixture.counts.started, 1)
            XCTAssertEqual(fixture.counts.stopped, result == -1 ? 1 : 0)
        }
    }

    private enum FixtureError: Error {
        case unavailable
    }

    @MainActor
    private final class AppStateRead {
        var canLoad = false

        nonisolated deinit {}
    }

    private func makeStore() -> AppDataStore {
        AppDataStore(container: PersistenceController(inMemory: true).container, startsBackgroundServices: false,
                     defersNotificationUpdatesUntilStartup: true)
    }

    private func makeEvent(eventStore: EKEventStore, date: Date) -> EKEvent {
        let event = EKEvent(eventStore: eventStore)
        event.calendar = EKCalendar(for: .event, eventStore: eventStore)
        event.title = "Spring event"
        event.startDate = date
        event.endDate = date.addingTimeInterval(3600)
        return event
    }

    private func loadReport(_ loader: YearInReviewDataLoader, store: AppDataStore) async -> YearInReviewReport {
        await loader.loadReport(for: 2026, store: store, isDiaryTextHidden: true, weekStart: .sunday,
                                referenceDate: reference, calendar: calendar)
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private var reference: Date { date(2026, 12, 4) }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }
}

private nonisolated final class QueryFixture: Sendable {
    private struct State: Sendable {
        var callback: (@Sendable (Int) -> Void)?
        var created = 0
        var started = 0
        var stopped = 0
    }

    private let state = OSAllocatedUnfairLock(initialState: State())
    private let signal = AsyncStream<Void>.makeStream()

    var started: AsyncStream<Void> { signal.stream }

    var counts: (created: Int, started: Int, stopped: Int) {
        state.withLock { ($0.created, $0.started, $0.stopped) }
    }

    func run() async -> Int {
        await StoppableHealthQuery.run(
            fallback: -1,
            makeQuery: { callback in
                self.state.withLock {
                    $0.created += 1
                    $0.callback = callback
                }
                return 1
            },
            execute: { _ in
                self.state.withLock { $0.started += 1 }
                self.signal.continuation.yield()
                self.signal.continuation.finish()
            },
            stop: { _ in self.state.withLock { $0.stopped += 1 } }
        )
    }

    func complete() {
        let callback = state.withLock { $0.callback }
        callback?(42)
    }
}
