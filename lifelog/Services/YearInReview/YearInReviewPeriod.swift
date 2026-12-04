import Foundation

nonisolated struct YearInReviewPeriod: Sendable, Equatable {
    let calendar: Calendar
    let start: Date
    let endExclusive: Date
    let isYearInProgress: Bool
    let isFuture: Bool

    var end: Date { endExclusive.addingTimeInterval(-1) }
    var days: [Date] {
        HealthQueryWindow(start: start, endExclusive: endExclusive, calendar: calendar)?.summaryDays ?? []
    }

    nonisolated static func civilCalendar(from source: Calendar = .current) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = source.locale
        calendar.timeZone = source.timeZone
        calendar.firstWeekday = source.firstWeekday
        calendar.minimumDaysInFirstWeek = source.minimumDaysInFirstWeek
        return calendar
    }

    init?(year: Int, referenceDate: Date, calendar: Calendar) {
        let calendar = Self.civilCalendar(from: calendar)
        guard let first = calendar.date(from: DateComponents(year: year, month: 1, day: 1)),
              calendar.component(.year, from: first) == year,
              let yearEnd = calendar.dateInterval(of: .year, for: first)?.end,
              let referenceDay = calendar.dateInterval(of: .day, for: referenceDate) else { return nil }
        self.calendar = calendar
        start = calendar.startOfDay(for: first)
        let currentYear = calendar.component(.year, from: referenceDate)
        isFuture = year > currentYear
        endExclusive = year == currentYear ? min(yearEnd, referenceDay.end) : yearEnd
        isYearInProgress = year == currentYear && endExclusive < yearEnd
    }

    func contains(_ date: Date) -> Bool {
        !isFuture && start <= date && date < endExclusive
    }

    static func defaultLetterDelivery(
        for year: Int, referenceDate: Date, calendar: Calendar
    ) -> (targetYear: Int, deliveryDate: Date) {
        let calendar = civilCalendar(from: calendar)
        let (nextYear, overflow) = year.addingReportingOverflow(1)
        if !overflow {
            for day in [1, 31] {
                if let date = calendar.date(from: DateComponents(year: nextYear, month: 12, day: day, hour: 9)),
                   date > referenceDate {
                    return (calendar.component(.year, from: date), date)
                }
            }
        }
        let date = calendar.date(byAdding: .year, value: 1, to: referenceDate)
            ?? referenceDate.addingTimeInterval(365 * 24 * 3600)
        return (calendar.component(.year, from: date), date)
    }
}
