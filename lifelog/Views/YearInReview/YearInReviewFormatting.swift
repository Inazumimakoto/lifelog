import Foundation

extension YearInReviewL10n {
    static func decimal(_ value: Double) -> String {
        formatted(.decimal(value)) { value.formatted(.number.precision(.fractionLength(0...1))) }
    }

    static func percentage(_ fraction: Double) -> String {
        fraction.formatted(.percent.precision(.fractionLength(0...1)))
    }

    static func duration(minutes: Double) -> String {
        let rounded = Int64(minutes.rounded())
        return formatted(.minutes(rounded)) {
            Duration.seconds(rounded * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
        }
    }

    static func distance(km: Double) -> String {
        formatted(.distance(km)) {
            Measurement(value: km, unit: UnitLength.kilometers)
                .formatted(.measurement(width: .abbreviated, usage: .asProvided,
                                        numberFormatStyle: .number.precision(.fractionLength(0...1))))
        }
    }

    static func energy(kcal: Double) -> String {
        formatted(.energy(kcal)) {
            Measurement(value: kcal, unit: UnitEnergy.kilocalories)
                .formatted(.measurement(width: .abbreviated, usage: .asProvided,
                                        numberFormatStyle: .number.precision(.fractionLength(0))))
        }
    }

    static func clock(minutes: Int) -> String {
        var components = DateComponents()
        components.calendar = YearInReviewPeriod.civilCalendar(from: .current)
        components.hour = minutes / 60
        components.minute = minutes % 60
        return components.date?.formatted(date: .omitted, time: .shortened) ?? ""
    }

    static func month(_ month: Int, year: Int, includeYear: Bool = false, calendar: Calendar = .current) -> String {
        let civil = YearInReviewPeriod.civilCalendar(from: calendar)
        guard let date = civil.date(from: DateComponents(year: year, month: month, day: 1)) else { return String(month) }
        let style = Date.FormatStyle(locale: civil.locale ?? .current, calendar: civil, timeZone: civil.timeZone)
        return date.formatted(includeYear ? style.year().month(.wide) : style.month(.abbreviated))
    }

    static func comparison(_ comparison: YearInReviewDistanceComparison) -> String {
        switch comparison {
        case .yamanoteLoops(let count): yamanote(count)
        case .tokyoOsakaTrips(let count): tokyoOsaka(count)
        case .japanLengthPercent(let percent): japanLength(percent)
        case .fullMarathons(let count): marathons(count)
        case .earthCircumferencePercent(let percent, let count): earth(percent, marathons: count)
        }
    }

    static func personality(_ kind: YearInReviewPersonalityKind) -> (title: Self, detail: Self) {
        switch kind {
        case .explorer: (.explorer, .explorerDetail)
        case .habitMaster: (.habitMaster, .habitMasterDetail)
        case .taskCrusher: (.taskCrusher, .taskCrusherDetail)
        case .storyteller: (.storyteller, .storytellerDetail)
        case .nightCreator: (.nightCreator, .nightCreatorDetail)
        case .morningSprinter: (.morningSprinter, .morningSprinterDetail)
        case .socialConnector: (.socialConnector, .socialConnectorDetail)
        case .balancedAllRounder: (.balancedAllRounder, .balancedAllRounderDetail)
        }
    }

    static func evidence(_ item: YearInReviewPersonalityEvidence) -> String {
        switch item {
        case .eventsCompleted(let count): eventEvidence(count)
        case .tasksCompleted(let count): taskEvidence(count)
        case .habitStreak(let count): streak(count)
        case .diaryDays(let count): diaryEvidence(count)
        case .uniqueSpots(let count): spotEvidence(count)
        case .totalSteps(let count): stepEvidence(count)
        case .earlyWake(let minutes): wakeEvidence(clock(minutes: minutes))
        case .lateBedtime(let minutes): bedEvidence(clock(minutes: minutes))
        case .visitTagTop(let name, let count): tagEvidence(name, count: count)
        case .perfectHabitDays(let count): perfectEvidence(count)
        }
    }
}
