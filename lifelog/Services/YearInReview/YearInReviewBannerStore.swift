import Foundation

@MainActor
final class YearInReviewBannerStore {
    private static let key = "dismissedYearInReviewBannerYears"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    nonisolated deinit {}

    func isDismissed(year: Int) -> Bool {
        dismissedYears().contains(year)
    }

    func dismiss(year: Int) {
        var years = dismissedYears()
        guard years.insert(year).inserted else { return }
        defaults.set(years.sorted(), forKey: Self.key)
    }

    func dismissedYears() -> Set<Int> {
        Set(defaults.array(forKey: Self.key) as? [Int] ?? [])
    }

    func resetAll() {
        defaults.removeObject(forKey: Self.key)
    }
}
