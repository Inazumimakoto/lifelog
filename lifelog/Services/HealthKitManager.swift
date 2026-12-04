//
//  HealthKitManager.swift
//  lifelog
//
//  Created by Codex on 2025/11/15.
//

import Foundation
import HealthKit
import os

@MainActor
class HealthKitManager {
    
    static let shared = HealthKitManager()
    let healthStore = HKHealthStore()
    
    private let legacyReadTypes: Set<HKObjectType> = [
        HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!,
        HKObjectType.quantityType(forIdentifier: .stepCount)!,
        HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
        HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
        HKObjectType.quantityType(forIdentifier: .appleExerciseTime)!,
        HKObjectType.categoryType(forIdentifier: .appleStandHour)!
    ]

    private var readTypes: Set<HKObjectType> {
        legacyReadTypes.union([HKObjectType.activitySummaryType()])
    }
    
    private init() { }
    nonisolated deinit {}

    /// HealthKit reports whether a request sheet is needed, never which read permissions were granted.
    func authorizationRequestStatus() async -> HKAuthorizationRequestStatus {
        guard HKHealthStore.isHealthDataAvailable() else { return .unknown }
        return (try? await healthStore.statusForAuthorizationRequest(toShare: [], read: readTypes)) ?? .unknown
    }
    
    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            return false
        }

        do {
            try await healthStore.requestAuthorization(toShare: [], read: readTypes)
            return true
        } catch {
            AppLogger.health.error("Error requesting HealthKit authorization: \(error.localizedDescription)")
            return false
        }
    }

    /// 権限ダイアログを表示済みかどうか(読み取り権限の許可/拒否そのものは HealthKit が公開しない)
    func hasPreviouslyRequestedAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else {
            return false
        }

        do {
            // Backfill old grants without treating the newly added ring-summary
            // type as evidence that legacy sleep/steps were never requested.
            let status = try await healthStore.statusForAuthorizationRequest(toShare: [], read: legacyReadTypes)
            return status == .unnecessary
        } catch {
            AppLogger.health.error("Error checking HealthKit authorization request status: \(error.localizedDescription)")
            return false
        }
    }
    
    func fetchHealthData(for lastNDays: Int) async -> [HealthSummary] {
        let calendar = Calendar.current
        guard let window = HealthQueryWindow(lastNDays: lastNDays, calendar: calendar) else { return [] }
        return await fetchHealthData(in: window, calendar: calendar)
    }

    func fetchHealthData(from start: Date, to endExclusive: Date) async -> [HealthSummary] {
        await fetchHealthData(from: start, to: endExclusive, calendar: .current)
    }

    @concurrent nonisolated func fetchHealthData(from start: Date, to endExclusive: Date, calendar: Calendar) async -> [HealthSummary] {
        guard let window = HealthQueryWindow(start: start, endExclusive: endExclusive, calendar: calendar) else { return [] }
        return await fetchHealthData(in: window, calendar: calendar)
    }

    @concurrent nonisolated private func fetchHealthData(in window: HealthQueryWindow, calendar: Calendar) async -> [HealthSummary] {
        // Independent queries run together, then ring summaries supply the
        // actual per-day goals (§4.8).
        async let sleepResult = fetchSleepData(from: window.start, to: window.endExclusive, calendar: calendar)
        async let stepsResult = fetchCumulativeQuantity(for: .stepCount, from: window.start, to: window.endExclusive, calendar: calendar)
        async let energyResult = fetchCumulativeQuantity(for: .activeEnergyBurned, from: window.start, to: window.endExclusive, calendar: calendar)
        async let exerciseResult = fetchCumulativeQuantity(for: .appleExerciseTime, from: window.start, to: window.endExclusive, calendar: calendar)
        async let standResult = fetchStandHours(from: window.start, to: window.endExclusive, calendar: calendar)
        async let fitnessResult = fetchFitnessData(from: window.start, to: window.endExclusive, calendar: calendar)
        let (sleepData, steps, activeEnergy, exerciseTime, standHours, fitnessData) = await (
            sleepResult, stepsResult, energyResult, exerciseResult, standResult, fitnessResult
        )
        guard !_Concurrency.Task.isCancelled else { return [] }

        var summaries: [Date: HealthSummary] = [:]
        summaries.reserveCapacity(window.summaryDays.count)
        for date in window.summaryDays {
            summaries[date] = HealthSummary(date: date)
        }

        for (date, sleepInfo) in sleepData {
            summaries[date]?.sleepStart = sleepInfo.start
            summaries[date]?.sleepEnd = sleepInfo.end
            summaries[date]?.sleepHours = sleepInfo.duration
            summaries[date]?.sleepStages = sleepInfo.stages.compactMap { interval in
                guard let stage = Self.sleepStageType(for: interval.state) else { return nil }
                return SleepStage(start: interval.start, end: interval.end, stage: stage)
            }
        }
        
        for (date, value) in steps {
            summaries[date]?.steps = Int(value)
        }
        
        for (date, value) in activeEnergy {
            summaries[date]?.activeEnergy = value
        }
        
        for (date, value) in exerciseTime {
            summaries[date]?.exerciseMinutes = value
        }
        
        for (date, value) in standHours {
            summaries[date]?.standHours = value
        }

        for fitness in fitnessData {
            summaries[fitness.date]?.activeEnergy = fitness.activeEnergy
            summaries[fitness.date]?.moveMinutes = fitness.moveMinutes
            summaries[fitness.date]?.exerciseMinutes = fitness.exerciseMinutes
            summaries[fitness.date]?.standHours = fitness.standHours
            summaries[fitness.date]?.activeEnergyGoal = fitness.activeEnergyGoal
            summaries[fitness.date]?.moveMinutesGoal = fitness.moveMinutesGoal
            summaries[fitness.date]?.exerciseMinutesGoal = fitness.exerciseMinutesGoal
            summaries[fitness.date]?.standHoursGoal = fitness.standHoursGoal
            summaries[fitness.date]?.fitnessMoveMode = fitness.fitnessMoveMode
        }
        
        return Array(summaries.values).sorted(by: { $0.date > $1.date })
    }
    
    private func fetchSleepData(from startDate: Date, to endDate: Date, calendar: Calendar) async -> [Date: SleepSampleAggregation.DailySummary] {
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        guard let bounds = SleepSampleAggregation.queryBounds(from: startDate, to: endDate, calendar: calendar) else {
            return [:]
        }
        // Read whole boundary samples plus the adjacent nights. Session wake-up
        // days, rather than individual stage end dates, select the requested days.
        return await runQuery(fallback: [:]) { complete in
            let predicate = HKQuery.predicateForSamples(withStart: bounds.start, end: bounds.end, options: [])
            return HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
                guard let samples = samples as? [HKCategorySample], error == nil else {
                    complete([:])
                    return
                }
                
                let normalized = samples.compactMap(Self.sleepSample(for:))
                complete(SleepSampleAggregation.aggregate(
                    normalized, from: startDate, to: endDate, calendar: calendar
                ))
            }
        }
    }

    nonisolated private static func sleepSample(for sample: HKCategorySample) -> SleepSampleAggregation.Sample? {
        guard let value = HKCategoryValueSleepAnalysis(rawValue: sample.value) else { return nil }
        let state: SleepSampleAggregation.State
        switch value {
        case .inBed: state = .inBed
        case .awake: state = .awake
        case .asleepUnspecified: state = .unspecified
        case .asleepCore: state = .core
        case .asleepDeep: state = .deep
        case .asleepREM: state = .rem
        default:
            return nil
        }
        let deviceIdentifier = sample.device?.localIdentifier ?? sample.sourceRevision.productType ?? ""
        let sourceIdentifier = sample.sourceRevision.source.bundleIdentifier + "|" + deviceIdentifier
        return SleepSampleAggregation.Sample(start: sample.startDate,
                                             end: sample.endDate,
                                             state: state,
                                             sourceIdentifier: sourceIdentifier)
    }

    nonisolated private static func sleepStageType(for state: SleepSampleAggregation.State) -> SleepStageType? {
        switch state {
        case .awake:
            return .awake
        case .rem:
            return .rem
        case .deep:
            return .deep
        case .core:
            return .core
        case .unspecified:
            return .unspecified
        case .inBed:
            return nil
        }
    }
    
    private func fetchCumulativeQuantity(for identifier: HKQuantityTypeIdentifier, from startDate: Date, to endDate: Date, calendar: Calendar) async -> [Date: Double] {
        let quantityType = HKQuantityType.quantityType(forIdentifier: identifier)!
        let anchorDate = calendar.startOfDay(for: startDate)
        let dailyInterval = DateComponents(day: 1)
        
        let query = HKStatisticsCollectionQuery(quantityType: quantityType,
                                                quantitySamplePredicate: HKQuery.predicateForSamples(
                                                    withStart: startDate, end: endDate, options: []
                                                ),
                                                options: .cumulativeSum,
                                                anchorDate: anchorDate,
                                                intervalComponents: dailyInterval)
        
        return await runQuery(fallback: [:]) { complete in
            query.initialResultsHandler = { _, results, _ in
                guard let results = results else {
                    complete([:])
                    return
                }
                
                var dailyData: [Date: Double] = [:]
                // enumerateStatistics includes the bucket containing its end
                // date; stop before tomorrow to avoid creating an extra bucket.
                results.enumerateStatistics(from: startDate, to: endDate.addingTimeInterval(-1)) { statistics, stop in
                    if let sum = statistics.sumQuantity() {
                        let unit: HKUnit
                        switch identifier {
                        case .stepCount: unit = .count()
                        case .activeEnergyBurned: unit = .kilocalorie()
                        case .appleExerciseTime: unit = .minute()
                        default: unit = .count()
                        }
                        dailyData[statistics.startDate] = sum.doubleValue(for: unit)
                    }
                }
                complete(dailyData)
            }
            return query
        }
    }
    
    private func fetchStandHours(from startDate: Date, to endDate: Date, calendar: Calendar) async -> [Date: Double] {
        let standType = HKObjectType.categoryType(forIdentifier: .appleStandHour)!
        return await runQuery(fallback: [:]) { complete in
            let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)
            return HKSampleQuery(sampleType: standType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, error in
                guard let samples = samples as? [HKCategorySample], error == nil else {
                    complete([:])
                    return
                }
                
                var standDataByDay: [Date: Set<Int>] = [:]
                
                for sample in samples where sample.value == HKCategoryValueAppleStandHour.stood.rawValue {
                    let day = calendar.startOfDay(for: sample.startDate)
                    let hour = calendar.component(.hour, from: sample.startDate)
                    
                    standDataByDay[day, default: []].insert(hour)
                }
                
                let standHours = standDataByDay.mapValues { Double($0.count) }
                complete(standHours)
            }
        }
    }

    func runQuery<Value: Sendable>(
        fallback: Value, makeQuery: @Sendable (@escaping @Sendable (Value) -> Void) -> HKQuery
    ) async -> Value {
        let store = healthStore
        return await StoppableHealthQuery.run(
            fallback: fallback, makeQuery: makeQuery,
            execute: { store.execute($0) }, stop: { store.stop($0) }
        )
    }
}

nonisolated enum StoppableHealthQuery {
    private enum Phase<Query: Sendable, Value: Sendable>: Sendable {
        case idle
        case starting(CheckedContinuation<Value, Never>)
        case running(Query, CheckedContinuation<Value, Never>)
        case cancellingStart(CheckedContinuation<Value, Never>)
        case finished
    }

    static func run<Query: Sendable, Value: Sendable>(
        fallback: Value,
        makeQuery: @Sendable (@escaping @Sendable (Value) -> Void) -> Query,
        execute: @Sendable (Query) -> Void,
        stop: @Sendable (Query) -> Void
    ) async -> Value {
        guard !_Concurrency.Task.isCancelled else { return fallback }
        let state = OSAllocatedUnfairLock(initialState: Phase<Query, Value>.idle)
        return await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                let query = makeQuery { value in
                    let active = state.withLock { phase -> CheckedContinuation<Value, Never>? in
                        switch phase {
                        case let .starting(active), let .running(_, active):
                            phase = .finished
                            return active
                        default:
                            return nil
                        }
                    }
                    active?.resume(returning: value)
                }
                let shouldStart = state.withLock { phase in
                    guard case .idle = phase else { return false }
                    phase = .starting(continuation)
                    return true
                }
                guard shouldStart else {
                    continuation.resume(returning: fallback)
                    return
                }

                // Execute and stop outside the lock, since either may dispatch
                // the callback. A cancellation during launch waits until execute returns.
                execute(query)
                let cancelled = state.withLock { phase -> CheckedContinuation<Value, Never>? in
                    switch phase {
                    case let .starting(active):
                        phase = .running(query, active)
                        return nil
                    case let .cancellingStart(active):
                        phase = .finished
                        return active
                    default:
                        return nil
                    }
                }
                if let cancelled {
                    stop(query)
                    cancelled.resume(returning: fallback)
                }
            }
        } onCancel: {
            let active = state.withLock { phase -> (Query, CheckedContinuation<Value, Never>)? in
                switch phase {
                case .idle:
                    phase = .finished
                case let .starting(continuation):
                    phase = .cancellingStart(continuation)
                case let .running(query, continuation):
                    phase = .finished
                    return (query, continuation)
                default:
                    break
                }
                return nil
            }
            if let (query, continuation) = active {
                stop(query)
                continuation.resume(returning: fallback)
            }
        }
    }
}
