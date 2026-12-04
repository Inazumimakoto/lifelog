import SwiftUI

struct YearInReviewSleepFitnessSlideView: View {
    let data: YearInReviewSleepFitnessData

    private let bedtime: String?
    private let wakeTime: String?
    private let bestSleep: String?
    private let deepSleep: String?
    private let latestNight: String?
    private let rings: String?
    private let energy: String?
    private let exercise: String?

    init(data: YearInReviewSleepFitnessData) {
        self.data = data
        bedtime = data.averageBedtimeMinutes.map { YearInReviewL10n.clock(minutes: $0) }
        wakeTime = data.averageWakeTimeMinutes.map { YearInReviewL10n.clock(minutes: $0) }
        bestSleep = data.bestSleepDay.map {
            $0.date.formatted(date: .long, time: .omitted) + " · " + YearInReviewL10n.duration(minutes: $0.sleepHours * 60)
        }
        deepSleep = data.bestSleepDay?.deepSleepMinutes.map { YearInReviewL10n.duration(minutes: $0) }
        latestNight = data.latestBedtimeDay.map {
            $0.bedtime.formatted(date: .long, time: .omitted) + " · " + $0.bedtime.formatted(date: .omitted, time: .shortened)
        }
        let details = Self.details(for: data)
        rings = details.rings.map { $0.formatted() }
        energy = details.energy.map { YearInReviewL10n.energy(kcal: $0) }
        exercise = details.exercise.map { YearInReviewL10n.duration(minutes: $0) }
    }

    private nonisolated static func details(for data: YearInReviewSleepFitnessData) -> (rings: Int?, energy: Double?, exercise: Double?) {
        let sleep = data.averageSleepHours != nil
        let rings = sleep ? data.allThreeRingsClosedDays : nil
        let energy = sleep || data.allThreeRingsClosedDays != nil ? data.totalActiveEnergyKcal : nil
        let exercise = sleep || data.allThreeRingsClosedDays != nil || data.totalActiveEnergyKcal != nil ? data.totalExerciseMinutes : nil
        return (rings, energy, exercise)
    }

    nonisolated static func animationEnd(for data: YearInReviewSleepFitnessData) -> TimeInterval {
        let details = details(for: data)
        var end = 0.2 + 1.05
        if data.recordedSleepDays > 0 {
            end = (data.latestBedtimeDay != nil ? 3.15 : data.bestSleepDay != nil ? 2.4 : 1.5) + 0.55
        }
        if details.rings != nil || details.energy != nil || details.exercise != nil {
            end = max(end, (data.averageSleepHours != nil ? 4.1 : 1.5) + 0.55)
        }
        return end
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ReviewHeading(title: .sleepFitness, symbol: "moon.fill")
            ReviewMotionReader { motion in headline(motion) }
                .reviewBeat(from: 0.2)
            if data.recordedSleepDays > 0 {
                ReviewPanel {
                    if let type = data.chronotype {
                        let label: YearInReviewL10n = switch type {
                        case .earlyBird: .earlyBird
                        case .balanced: .balanced
                        case .nightOwl: .nightOwl
                        }
                        ReviewPill(text: label.text, symbol: type == .earlyBird ? "sunrise.fill" : "moon.fill")
                    }
                    if let bedtime {
                        ReviewMetric(label: .bedtime, value: bedtime)
                    }
                    if let wakeTime {
                        ReviewMetric(label: .wakeTime, value: wakeTime)
                    }
                    if let bestSleep {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(YearInReviewL10n.bestSleep.text).font(.headline)
                            Text(verbatim: bestSleep)
                            if let deepSleep {
                                ReviewMetric(label: .deepSleep, value: deepSleep)
                            }
                        }
                        .reviewBeat(from: 2.4)
                    }
                    if let latestNight {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(YearInReviewL10n.latestNight.text).font(.headline)
                            Text(verbatim: latestNight)
                        }
                        .reviewBeat(from: 3.15)
                    }
                }
                .reviewBeat(from: 1.5)
            }
            fitnessDetails
        }
    }

    @ViewBuilder private func headline(_ motion: YearInReviewMotion) -> some View {
        if let hours = data.averageSleepHours {
            ReviewHero(value: YearInReviewL10n.duration(minutes: motion.value(hours * 60, from: 0.2, duration: 1.05)), label: .averageSleep)
        } else if let closed = data.allThreeRingsClosedDays {
            ReviewHero(value: YearInReviewL10n.number(motion.count(closed, from: 0.2, duration: 1.05)), label: .rings)
        } else if let kcal = data.totalActiveEnergyKcal {
            ReviewHero(value: YearInReviewL10n.energy(kcal: motion.value(kcal, from: 0.2, duration: 1.05)), label: .energy)
        } else if let minutes = data.totalExerciseMinutes {
            ReviewHero(value: YearInReviewL10n.duration(minutes: motion.value(minutes, from: 0.2, duration: 1.05)), label: .exercise)
        }
    }

    @ViewBuilder private var fitnessDetails: some View {
        if rings != nil || energy != nil || exercise != nil {
            ReviewPanel {
                if let rings { ReviewMetric(label: .rings, value: rings) }
                if let energy { ReviewMetric(label: .energy, value: energy) }
                if let exercise { ReviewMetric(label: .exercise, value: exercise) }
            }
            .reviewBeat(from: data.averageSleepHours != nil ? 4.1 : 1.5)
        }
    }
}
