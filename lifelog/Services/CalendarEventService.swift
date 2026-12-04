//
//  CalendarEventService.swift
//  lifelog
//
//  Created by Codex on 2025/11/22.
//

import Foundation
import EventKit
import os

@MainActor
final class CalendarEventService {
    private lazy var eventStore = EKEventStore()
    private static let eventQuery = CalendarEventQueryCoordinator()

    // Match AppDataStore's workaround for isolated teardown on iOS 26.1.
    nonisolated deinit {}

    func requestAccessIfNeeded(shouldPrompt: Bool) async -> Bool {
        // Demo data must not request access to or import the device calendars.
        guard !PersistenceController.isSimulatorDemoMode else { return false }
        let status = EKEventStore.authorizationStatus(for: .event)
        switch status {
        case .fullAccess:
            return true
        case .writeOnly:
            return false
        case .notDetermined:
            guard shouldPrompt else { return false }
            do {
                return try await eventStore.requestFullAccessToEvents()
            } catch {
                return false
            }
        default:
            return false
        }
    }

    func fetchEvents(from startDate: Date, to endDate: Date) async throws -> [EKEvent] {
        guard !PersistenceController.isSimulatorDemoMode else { return [] }
        guard Self.hasFullCalendarAccess else { return [] }
        guard startDate <= endDate else { return [] }

        // EventKit's async-looking wrapper must not run its synchronous database
        // query on MainActor: this range can contain two years of recurring events.
        return await Self.eventQuery.fetchEvents(from: startDate, to: endDate)
    }

    func fetchEventSnapshots(from startDate: Date, to endDate: Date) async -> [CalendarEvent] {
        guard !PersistenceController.isSimulatorDemoMode, Self.hasFullCalendarAccess else { return [] }
        return await Self.eventQuery.fetchEventSnapshots(from: startDate, to: endDate)
    }

    func refreshCalendarLinks(store: AppDataStore) {
        guard !PersistenceController.isSimulatorDemoMode else { return }
        // Only access calendars if authorized
        guard Self.hasFullCalendarAccess else { return }
        
        let calendars = eventStore.calendars(for: .event)
        store.updateCalendarLinks(with: calendars)
    }

    private static var hasFullCalendarAccess: Bool {
        EKEventStore.authorizationStatus(for: .event) == .fullAccess
    }
}

/// Launch, Today and Journal can request the same range before the first fetch
/// finishes. Join that in-flight query across service instances, then discard it
/// so an explicit subsequent refresh still reads current calendar data.
@MainActor
final class CalendarEventQueryCoordinator {
    private struct Range: Hashable {
        let start: Date
        let end: Date
    }

    private let query: CalendarEventQuery
    private var inFlight: [Range: _Concurrency.Task<[EKEvent], Never>] = [:]

    init(query: CalendarEventQuery = CalendarEventQuery()) {
        self.query = query
    }

    nonisolated deinit {}

    func fetchEvents(from startDate: Date, to endDate: Date) async -> [EKEvent] {
        guard startDate <= endDate else { return [] }
        let range = Range(start: startDate, end: endDate)
        if let pending = inFlight[range] {
            return await pending.value
        }
        let pending = _Concurrency.Task {
            await query.fetchEvents(from: startDate, to: endDate)
        }
        inFlight[range] = pending
        defer { inFlight.removeValue(forKey: range) }
        return await pending.value
    }

    func fetchEventSnapshots(from startDate: Date, to endDate: Date) async -> [CalendarEvent] {
        await query.fetchEventSnapshots(from: startDate, to: endDate)
    }
}

/// A separate store confines synchronous EventKit reads to one serial queue.
/// The main-actor store above remains responsible for authorization and links.
nonisolated final class CalendarEventQuery: @unchecked Sendable {
    private let queue = DispatchQueue(label: "lifelify.calendar-query", qos: .userInitiated)
    private let eventStore: EKEventStore
    private let query: (@Sendable (Date, Date) -> [EKEvent])?

    init(query: (@Sendable (Date, Date) -> [EKEvent])? = nil) {
        eventStore = EKEventStore()
        self.query = query
    }

    func fetchEvents(from startDate: Date, to endDate: Date) async -> [EKEvent] {
        guard startDate <= endDate else { return [] }
        return await withCheckedContinuation { continuation in
            queue.async {
                continuation.resume(returning: self.events(from: startDate, to: endDate))
            }
        }
    }

    func fetchEventSnapshots(from startDate: Date, to endDate: Date) async -> [CalendarEvent] {
        guard startDate <= endDate, !_Concurrency.Task.isCancelled else { return [] }
        let result = AsyncStream<[CalendarEvent]>.makeStream()
        let cancelled = OSAllocatedUnfairLock(initialState: false)
        result.continuation.onTermination = { termination in
            if case .cancelled = termination { cancelled.withLock { $0 = true } }
        }
        // EventKit's synchronous read cannot be interrupted. Let the caller go
        // on cancellation and skip queued reads or extraction of discarded results.
        queue.async {
            defer { result.continuation.finish() }
            guard !cancelled.withLock({ $0 }) else { return }
            let rawEvents = self.events(from: startDate, to: endDate)
            var events: [CalendarEvent] = []
            events.reserveCapacity(rawEvents.count)
            for event in rawEvents {
                guard !cancelled.withLock({ $0 }) else { return }
                events.append(CalendarEvent(event: event, categoryName: ""))
            }
            result.continuation.yield(events)
        }
        var iterator = result.stream.makeAsyncIterator()
        return await iterator.next() ?? []
    }

    private func events(from startDate: Date, to endDate: Date) -> [EKEvent] {
        if let query { return query(startDate, endDate) }
        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
        return eventStore.events(matching: predicate)
    }
}
