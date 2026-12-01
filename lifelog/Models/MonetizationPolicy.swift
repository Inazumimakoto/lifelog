import Foundation

/// Product limits shared by native capture and editing. Existing data is never truncated.
nonisolated struct MonetizationPolicy: Equatable, Sendable {
    static let isBillingTemporarilyDisabled = false
    static let freeHabitLimit = 3
    static let freeCountdownLimit = 1

    let isPremiumUnlocked: Bool

    init(billingDisabled: Bool = Self.isBillingTemporarilyDisabled,
         storefrontCountryCode: String, hasPremiumEntitlement: Bool) {
        isPremiumUnlocked = billingDisabled || Self.isJapanStorefront(countryCode: storefrontCountryCode)
            || hasPremiumEntitlement
    }

    static func isJapanStorefront(countryCode: String) -> Bool {
        let code = countryCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return code == "JP" || code == "JPN"
    }

    var canUseHabitGrass: Bool { isPremiumUnlocked }
    var canUseReviewMap: Bool { isPremiumUnlocked }
    var canUseDiaryLocation: Bool { isPremiumUnlocked }
    var canUseLetters: Bool { isPremiumUnlocked }
    var canUseWallpaperCalendar: Bool { isPremiumUnlocked }
    var canUseWidgets: Bool { isPremiumUnlocked }
    var canUseCustomTheme: Bool { isPremiumUnlocked }
    var canUseDiaryVideo: Bool { isPremiumUnlocked }

    var activeHabitLimit: Int? { isPremiumUnlocked ? nil : Self.freeHabitLimit }
    // The existing native "countdown" screen counts all anniversary rows, including "since".
    var anniversaryLimit: Int? { isPremiumUnlocked ? nil : Self.freeCountdownLimit }
    var diaryPhotoLimit: Int? { nil }

    func canAddHabit(activeHabitCount: Int) -> Bool {
        activeHabitLimit.map { activeHabitCount < $0 } ?? true
    }

    func canAddCountdown(currentCount: Int) -> Bool {
        anniversaryLimit.map { currentCount < $0 } ?? true
    }
}
