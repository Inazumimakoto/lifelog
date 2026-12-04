import Foundation
import XCTest
@testable import lifelify

final class YearInReviewBannerPolicyTests: XCTestCase {
    func testSeasonalTargetYear_includesOnlyDecemberAndJanuary() {
        for (date, expected) in [
            (date(2026, 11, 30), nil), (date(2026, 12, 1), 2026), (date(2026, 12, 31), 2026),
            (date(2027, 1, 1), 2026), (date(2027, 1, 31), 2026), (date(2027, 2, 1), nil)
        ] {
            XCTAssertEqual(YearInReviewBannerPolicy.seasonalTargetYear(for: date, calendar: calendar), expected)
        }
    }

    func testSeasonalTargetYear_usesGregorianYearWithEraCalendars() {
        for identifier in [Calendar.Identifier.japanese, .buddhist] {
            var source = Calendar(identifier: identifier)
            source.timeZone = calendar.timeZone
            XCTAssertEqual(YearInReviewBannerPolicy.seasonalTargetYear(for: date(2026, 12, 1), calendar: source), 2026)
            XCTAssertEqual(YearInReviewBannerPolicy.seasonalTargetYear(for: date(2027, 1, 31), calendar: source), 2026)
            XCTAssertNil(YearInReviewBannerPolicy.seasonalTargetYear(for: date(2027, 2, 1), calendar: source))
        }
    }

    func testVisibleBannerYear_requiresDataForTheUndismissedSeasonalYear() {
        func visible(_ date: Date, dismissed: Set<Int> = [], available: [Int] = [2026, 2027]) -> Int? {
            YearInReviewBannerPolicy.visibleBannerYear(
                referenceDate: date, dismissedYears: dismissed, availableYears: available, calendar: calendar
            )
        }
        XCTAssertEqual(visible(date(2026, 12, 1)), 2026)
        XCTAssertEqual(visible(date(2027, 1, 31)), 2026)
        XCTAssertNil(visible(date(2027, 2, 1)))
        XCTAssertNil(visible(date(2027, 1, 31), dismissed: [2026]))
        XCTAssertEqual(visible(date(2027, 12, 1), dismissed: [2026]), 2027)
        XCTAssertNil(visible(date(2027, 1, 31), available: [2027]))
        XCTAssertNil(visible(date(2027, 1, 31), available: []))
    }

    @MainActor
    func testBannerStore_persistsDismissalsAndResets() throws {
        let suite = "YearInReviewBannerPolicyTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = YearInReviewBannerStore(defaults: defaults)
        XCTAssertTrue(store.dismissedYears().isEmpty)
        store.dismiss(year: 2026)
        store.dismiss(year: 2026)
        store.dismiss(year: 2024)

        let reopened = YearInReviewBannerStore(defaults: try XCTUnwrap(UserDefaults(suiteName: suite)))
        XCTAssertEqual(reopened.dismissedYears(), [2024, 2026])
        XCTAssertTrue(reopened.isDismissed(year: 2026))
        XCTAssertFalse(reopened.isDismissed(year: 2027))
        XCTAssertEqual(defaults.array(forKey: "dismissedYearInReviewBannerYears") as? [Int], [2024, 2026])
        reopened.resetAll()
        XCTAssertTrue(store.dismissedYears().isEmpty)
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }
}
