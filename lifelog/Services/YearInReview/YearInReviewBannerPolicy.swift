import Foundation

nonisolated enum YearInReviewBannerPolicy {
    static func seasonalTargetYear(for referenceDate: Date = Date(), calendar: Calendar = .current) -> Int? {
        let calendar = YearInReviewPeriod.civilCalendar(from: calendar)
        let year = calendar.component(.year, from: referenceDate)
        switch calendar.component(.month, from: referenceDate) {
        case 12: return year
        case 1: return year - 1
        default: return nil
        }
    }

    static func visibleBannerYear(
        referenceDate: Date = Date(), dismissedYears: Set<Int>, availableYears: [Int], calendar: Calendar = .current
    ) -> Int? {
        guard let target = seasonalTargetYear(for: referenceDate, calendar: calendar),
              !dismissedYears.contains(target), availableYears.contains(target) else { return nil }
        return target
    }
}
