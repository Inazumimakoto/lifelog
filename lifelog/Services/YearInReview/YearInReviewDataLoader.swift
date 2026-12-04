import EventKit
import Foundation

@MainActor
final class YearInReviewDataLoader {
    private struct ProbeKey: Equatable {
        let storeID: ObjectIdentifier
        let year: Int
        let period: YearInReviewPeriod
        let lastCalendarSyncDate: Date?
        let hasLoadedFullHistory: Bool
        let hasLoadedAppState: Bool
        let calendarAuthorizationStatus: EKAuthorizationStatus
        let links: [CalendarCategoryLink]
        let unavailableLinks: [CalendarCategoryLink]
    }

    private let calendarService = CalendarEventService()
    private let calendarAuthorizationStatus: () -> EKAuthorizationStatus
    private let loadCalendarAppState: @MainActor (AppDataStore) -> Bool
    private let fetchCalendarEvents: (@MainActor (Date, Date) async throws -> [EKEvent])?
    private let hasRequestedHealthAuthorization: @MainActor () async -> Bool
    private let fetchHealthData: @MainActor (Date, Date, Calendar) async -> [HealthSummary]
    private var cachedProbe: (key: ProbeKey, hasData: Bool, expiresAt: ContinuousClock.Instant)?

    init(
        calendarAuthorizationStatus: @escaping () -> EKAuthorizationStatus = { EKEventStore.authorizationStatus(for: .event) },
        loadCalendarAppState: @escaping @MainActor (AppDataStore) -> Bool = { $0.loadAppState() },
        fetchCalendarEvents: (@MainActor (Date, Date) async throws -> [EKEvent])? = nil,
        hasRequestedHealthAuthorization: @escaping @MainActor () async -> Bool = {
            await HealthKitManager.shared.hasPreviouslyRequestedAuthorization()
        },
        fetchHealthData: @escaping @MainActor (Date, Date, Calendar) async -> [HealthSummary] = {
            await HealthKitManager.shared.fetchHealthData(from: $0, to: $1, calendar: $2)
        }
    ) {
        self.calendarAuthorizationStatus = calendarAuthorizationStatus
        self.loadCalendarAppState = loadCalendarAppState
        self.fetchCalendarEvents = fetchCalendarEvents
        self.hasRequestedHealthAuthorization = hasRequestedHealthAuthorization
        self.fetchHealthData = fetchHealthData
    }

    nonisolated deinit {}

    /// A synchronous check of hydrated SwiftData and integration caches.
    func availableYears(store: AppDataStore, referenceDate: Date = Date(), calendar: Calendar = .current) -> [Int] {
        YearInReviewAggregator.availableYears(from: yearsSnapshot(store: store, referenceDate: referenceDate, calendar: calendar))
    }

    func loadAvailableYears(store: AppDataStore, referenceDate: Date, calendar: Calendar) async -> [Int] {
        let snapshot = yearsSnapshot(store: store, referenceDate: referenceDate, calendar: calendar)
        let worker = _Concurrency.Task.detached(priority: .utility) {
            YearInReviewAggregator.availableYears(from: snapshot)
        }
        return await Self.value(of: worker)
    }

    func invalidateSeasonalProbe() {
        cachedProbe = nil
    }

    func hasYearData(
        _ year: Int, store: AppDataStore, referenceDate: Date = Date(), calendar: Calendar = .current
    ) async -> Bool {
        guard !_Concurrency.Task.isCancelled,
              let period = YearInReviewPeriod(year: year, referenceDate: referenceDate, calendar: calendar),
              !period.isFuture else { return false }
        // New diaries are appended. A recent entry or health day can prove
        // eligibility before retaining a copy-on-write snapshot of all history.
        if let diary = store.diaryEntries.last,
           period.contains(YearInReviewAggregator.diaryDay(diary, calendar: period.calendar)) {
            return true
        }
        if let health = store.healthSummaries.first, period.contains(health.date),
           YearInReviewAggregator.healthHasSlideData(health) {
            return true
        }
        var snapshot = yearsSnapshot(store: store, referenceDate: referenceDate, calendar: period.calendar)
        var hasStoredData = await Self.hasSnapshotData(in: period, snapshot: snapshot)
        guard !_Concurrency.Task.isCancelled else { return false }
        // The cached result may have come from an external calendar whose access
        // was revoked while the worker ran.
        if hasStoredData, !snapshot.externalEvents.isEmpty, !canAccessCachedExternalEvents {
            snapshot.externalEvents = []
            hasStoredData = await Self.hasSnapshotData(in: period, snapshot: snapshot)
        }
        guard !_Concurrency.Task.isCancelled else { return false }
        if hasStoredData { return true }
        guard !PersistenceController.isSimulatorDemoMode else { return false }

        func key() -> ProbeKey {
            ProbeKey(
                storeID: ObjectIdentifier(store), year: year, period: period,
                lastCalendarSyncDate: store.lastCalendarSyncDate, hasLoadedFullHistory: store.hasLoadedFullHistory,
                hasLoadedAppState: store.hasLoadedAppState, calendarAuthorizationStatus: calendarAuthorizationStatus(),
                links: store.appState.calendarCategoryLinks, unavailableLinks: store.appState.unavailableCalendarCategoryLinks
            )
        }

        let clock = ContinuousClock()
        let initialKey = key()
        if let cachedProbe, cachedProbe.key == initialKey, clock.now < cachedProbe.expiresAt {
            return cachedProbe.hasData
        }
        let events = await fetchExternalEventSnapshots(in: period, enabled: prepareCalendarFetch(store: store))
        guard !_Concurrency.Task.isCancelled else { return false }
        let calendarKey = key()
        if let events, !events.isEmpty, let mapper = liveCalendarMapper(store: store) {
            let worker = _Concurrency.Task.detached(priority: .utility) {
                events.contains { event in
                    guard !_Concurrency.Task.isCancelled, let identifier = event.sourceCalendarIdentifier,
                          mapper.categoryName(for: identifier) != nil else { return false }
                    return EventQuerying.overlaps(event, rangeStart: period.start, rangeEndExclusive: period.endExclusive,
                                                  calendar: period.calendar)
                }
            }
            let hasEvents = await Self.value(of: worker)
            guard !_Concurrency.Task.isCancelled else { return false }
            if hasEvents, calendarKey == key() {
                cachedProbe = (calendarKey, true, clock.now.advanced(by: .seconds(300)))
                return true
            }
        }

        let health = await liveHealthData(in: period)
        guard !_Concurrency.Task.isCancelled else { return false }
        let hasHealthData = health.contains { period.contains($0.date) && YearInReviewAggregator.healthHasSlideData($0) }
        // Retain a short-lived result for repeated Today refreshes. Changes
        // to access, visibility, sync state or the report range bypass it.
        if calendarKey == key() {
            cachedProbe = (calendarKey, hasHealthData, clock.now.advanced(by: .seconds(300)))
        }
        return hasHealthData
    }

    private nonisolated static func hasSnapshotData(in period: YearInReviewPeriod, snapshot: YearInReviewYearsInput) async -> Bool {
        let worker = _Concurrency.Task.detached(priority: .utility) {
            YearInReviewAggregator.hasData(in: period, from: snapshot)
        }
        return await value(of: worker)
    }

    private nonisolated static func value<Result: Sendable>(of worker: _Concurrency.Task<Result, Never>) async -> Result {
        return await withTaskCancellationHandler {
            await worker.value
        } onCancel: {
            worker.cancel()
        }
    }

    private func yearsSnapshot(store: AppDataStore, referenceDate: Date, calendar: Calendar) -> YearInReviewYearsInput {
        YearInReviewYearsInput(
            referenceDate: referenceDate, calendar: YearInReviewPeriod.civilCalendar(from: calendar),
            localEvents: store.calendarEvents, calendarExceptions: store.calendarExceptions,
            externalEvents: accessibleCachedExternalEvents(store: store), tasks: store.tasks, habits: store.habits,
            habitRecords: store.habitRecords, diaryEntries: store.diaryEntries, healthSummaries: store.healthSummaries,
            letters: store.letters, sharedLetters: store.sharedLetters, anniversaries: store.anniversaries
        )
    }

    private var canAccessCachedExternalEvents: Bool {
        PersistenceController.isSimulatorDemoMode || calendarAuthorizationStatus() == .fullAccess
    }

    private func accessibleCachedExternalEvents(store: AppDataStore) -> [CalendarEvent] {
        canAccessCachedExternalEvents ? store.externalCalendarEvents : []
    }

    private func prepareCalendarFetch(store: AppDataStore) -> Bool {
        guard !_Concurrency.Task.isCancelled, !PersistenceController.isSimulatorDemoMode,
              calendarAuthorizationStatus() == .fullAccess,
              store.hasLoadedAppState || loadCalendarAppState(store) else { return false }
        calendarService.refreshCalendarLinks(store: store)
        return true
    }

    private func fetchExternalEventSnapshots(in period: YearInReviewPeriod, enabled: Bool) async -> [CalendarEvent]? {
        guard enabled, !_Concurrency.Task.isCancelled else { return nil }
        if let fetchCalendarEvents {
            guard let events = try? await fetchCalendarEvents(period.start, period.endExclusive),
                  !_Concurrency.Task.isCancelled else { return nil }
            return events.map { CalendarEvent(event: $0, categoryName: "") }
        }
        return await calendarService.fetchEventSnapshots(from: period.start, to: period.endExclusive)
    }

    private func liveCalendarMapper(store: AppDataStore) -> ExternalCalendarEventMapper? {
        guard calendarAuthorizationStatus() == .fullAccess, store.hasLoadedAppState else { return nil }
        return ExternalCalendarEventMapper(
            links: store.appState.calendarCategoryLinks, unavailableLinks: store.appState.unavailableCalendarCategoryLinks
        )
    }

    private func liveHealthData(in period: YearInReviewPeriod) async -> [HealthSummary] {
        guard !PersistenceController.isSimulatorDemoMode, !_Concurrency.Task.isCancelled,
              await hasRequestedHealthAuthorization(), !_Concurrency.Task.isCancelled else { return [] }
        return await fetchHealthData(period.start, period.endExclusive, period.calendar)
    }

    func loadReport(
        for year: Int, store: AppDataStore, isDiaryTextHidden: Bool, weekStart: CalendarWeekStart,
        referenceDate: Date = Date(), calendar: Calendar = .current, locale: Locale = .current
    ) async -> YearInReviewReport {
        let calendar = YearInReviewPeriod.civilCalendar(from: calendar)
        var input = YearInReviewInput(year: year, referenceDate: referenceDate, calendar: calendar, locale: locale,
                                      weekStart: weekStart, isDiaryTextHidden: isDiaryTextHidden)
        guard let period = YearInReviewPeriod(year: year, referenceDate: referenceDate, calendar: calendar),
              !period.isFuture, !_Concurrency.Task.isCancelled else { return YearInReviewAggregator.build(input: input) }

        let shouldFetchCalendar = prepareCalendarFetch(store: store)
        async let health = liveHealthData(in: period)
        async let calendarEvents = fetchExternalEventSnapshots(in: period, enabled: shouldFetchCalendar)
        await store.loadRemainingHistoryIncrementally()
        let (incoming, liveEvents) = await (health, calendarEvents)
        guard !_Concurrency.Task.isCancelled else { return YearInReviewAggregator.build(input: input) }
        let mapper = liveEvents.flatMap { _ in liveCalendarMapper(store: store) }
        input.externalEvents = mapper != nil ? [] : accessibleCachedExternalEvents(store: store)
        input.healthSummaries = store.healthSummaries

        let emotionTags = EmotionTagManager.shared.allTags
        input.emotionTags = emotionTags
        input.localizedEmotionTagNames = Dictionary(emotionTags.map { ($0.id, $0.localizedName) }, uniquingKeysWith: { first, _ in first })
        input.localEvents = store.calendarEvents
        input.calendarExceptions = store.calendarExceptions
        input.tasks = store.tasks
        input.habits = store.habits
        input.habitRecords = store.habitRecords
        input.diaryEntries = store.diaryEntries
        input.locationVisitTagDefinitions = store.locationVisitTagDefinitions
        input.letters = store.letters
        input.sharedLetters = store.sharedLetters
        input.anniversaries = store.anniversaries

        let worker = _Concurrency.Task.detached(priority: .userInitiated) { [input] in
            var input = input
            if let liveEvents, let mapper, !_Concurrency.Task.isCancelled {
                input.externalEvents = mapper.mapSnapshots(liveEvents)
            }
            return YearInReviewAggregator.build(input: input, liveHealthSummaries: incoming)
        }
        return await Self.value(of: worker)
    }
}
