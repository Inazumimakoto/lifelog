import SwiftUI
import XCTest
@testable import lifelify

@MainActor
final class MonetizationPolicyTests: XCTestCase {
    nonisolated deinit {}

    func testReleasePolicy_enablesBilling() {
        XCTAssertFalse(MonetizationPolicy.isBillingTemporarilyDisabled)
    }

    func testJapanStorefrontCodes_unlockAllPremiumFeaturesWithoutAnEntitlement() {
        for country in ["JP", "jp", "JPN", "jpn", " JpN\n"] {
            XCTAssertTrue(MonetizationPolicy.isJapanStorefront(countryCode: country), country)
            let policy = MonetizationPolicy(storefrontCountryCode: country, hasPremiumEntitlement: false)
            assertPremiumFeatures(in: policy, unlocked: true, country: country)
        }
        XCTAssertTrue(MonetizationPolicy.isJapanStorefront(countryCode: "", storefrontID: "143462"))
        XCTAssertTrue(MonetizationPolicy.isJapanStorefront(countryCode: "USA", storefrontID: " 143462 "))
        XCTAssertFalse(MonetizationPolicy.isJapanStorefront(countryCode: "USA", storefrontID: "143441"))
        let byID = MonetizationPolicy(storefrontCountryCode: "", storefrontID: "143462", hasPremiumEntitlement: false)
        assertPremiumFeatures(in: byID, unlocked: true, country: "storefrontID:143462")
    }

    func testStorefrontFallback_isolatesSandboxCacheFromProduction() throws {
        let suiteName = "MonetizationPolicyTests.SandboxIsolation.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let sandboxKey = MonetizationService.storefrontCountryCodeStorageKey(isSandbox: true)
        let productionKey = MonetizationService.storefrontCountryCodeStorageKey(isSandbox: false)
        XCTAssertNotEqual(sandboxKey, productionKey)

        // Sandbox (TestFlight) caches USA without polluting production fallback
        XCTAssertEqual(MonetizationService.fallbackStorefrontCountryCode(
            paymentQueueCountryCode: "USA", defaults: defaults, storageKey: sandboxKey, localeRegionCode: "JP"), "USA")
        XCTAssertEqual(MonetizationService.fallbackStorefrontCountryCode(
            paymentQueueCountryCode: nil, defaults: defaults, storageKey: productionKey, localeRegionCode: "JP"), "JP")
    }

    func testStorefrontFallback_prefersLastConfirmedCountryOverDeviceRegion() throws {
        let suiteName = "MonetizationPolicyTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        XCTAssertEqual(MonetizationService.fallbackStorefrontCountryCode(
            paymentQueueCountryCode: nil, defaults: defaults, localeRegionCode: "US"), "US")
        XCTAssertNil(defaults.string(forKey: MonetizationService.lastConfirmedStorefrontCountryCodeKey))

        XCTAssertEqual(MonetizationService.fallbackStorefrontCountryCode(
            paymentQueueCountryCode: "JPN", defaults: defaults, localeRegionCode: "US"), "JPN")
        let nextLaunchDefaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        let coldStartCountry = MonetizationService.fallbackStorefrontCountryCode(
            paymentQueueCountryCode: "", defaults: nextLaunchDefaults, localeRegionCode: "US")
        XCTAssertEqual(coldStartCountry, "JPN")
        XCTAssertTrue(MonetizationPolicy(storefrontCountryCode: coldStartCountry, hasPremiumEntitlement: false).canUseLetters)

        XCTAssertEqual(MonetizationService.fallbackStorefrontCountryCode(
            paymentQueueCountryCode: "USA", defaults: nextLaunchDefaults, localeRegionCode: "JP"), "USA")
        XCTAssertEqual(defaults.string(forKey: MonetizationService.lastConfirmedStorefrontCountryCodeKey), "USA")
    }

    func testCalendarDisplayModes_useDedicatedLocalizedLabels() throws {
        let englishURL = try XCTUnwrap(Bundle.main.url(forResource: "en", withExtension: "lproj"))
        let english = try XCTUnwrap(Bundle(url: englishURL))

        XCTAssertEqual(english.localizedString(forKey: "calendar.displayMode.week", value: nil, table: nil), "Week")
        XCTAssertEqual(english.localizedString(forKey: "calendar.displayMode.month", value: nil, table: nil), "Month")
        XCTAssertEqual(JournalViewModel.DisplayMode.week.displayName,
                       Bundle.main.localizedString(forKey: "calendar.displayMode.week", value: "週", table: nil))
        XCTAssertEqual(JournalViewModel.DisplayMode.month.displayName,
                       Bundle.main.localizedString(forKey: "calendar.displayMode.month", value: "月", table: nil))
    }

    func testOtherStorefrontCodes_requireAnEntitlementForPremiumFeatures() {
        for country in ["US", "USA", "GB", "GBR", "DE", "DEU", "FR", "FRA", "KR", "KOR", "", "JPNX"] {
            XCTAssertFalse(MonetizationPolicy.isJapanStorefront(countryCode: country), country)
            let free = MonetizationPolicy(storefrontCountryCode: country, hasPremiumEntitlement: false)
            let paid = MonetizationPolicy(storefrontCountryCode: country, hasPremiumEntitlement: true)
            assertPremiumFeatures(in: free, unlocked: false, country: country)
            assertPremiumFeatures(in: paid, unlocked: true, country: country)
        }
    }

    func testFreePolicy_appliesRegistrationLimitsAndKeepsPhotosUnlimited() {
        let policy = MonetizationPolicy(storefrontCountryCode: "USA", hasPremiumEntitlement: false)

        XCTAssertEqual(policy.activeHabitLimit, 3)
        XCTAssertTrue(policy.canAddHabit(activeHabitCount: 2))
        XCTAssertFalse(policy.canAddHabit(activeHabitCount: 3))
        XCTAssertFalse(policy.canAddHabit(activeHabitCount: 4))
        XCTAssertEqual(policy.anniversaryLimit, 1)
        XCTAssertTrue(policy.canAddCountdown(currentCount: 0))
        XCTAssertFalse(policy.canAddCountdown(currentCount: 1))
        XCTAssertFalse(policy.canAddCountdown(currentCount: 2))
        XCTAssertNil(policy.diaryPhotoLimit)
    }

    func testBillingDisabledOverride_unlocksPremiumFeaturesInAnyStorefront() {
        let policy = MonetizationPolicy(billingDisabled: true, storefrontCountryCode: "USA", hasPremiumEntitlement: false)
        assertPremiumFeatures(in: policy, unlocked: true, country: "USA")
    }

    func testThemeAccessExpiresAndReturns_preservesSavedColorsAndResolvesTheDefaultIcon() {
        let saved = AppTheme.Preset.mint.selection.storedValue
        let theme = AppTheme.Selection(storedValue: saved, legacyBackground: "")
        let free = MonetizationPolicy(storefrontCountryCode: "USA", hasPremiumEntitlement: false)
        let paid = MonetizationPolicy(storefrontCountryCode: "USA", hasPremiumEntitlement: true)

        let effectiveFreeTheme = theme.effective(canUseCustomTheme: free.canUseCustomTheme)
        XCTAssertEqual(effectiveFreeTheme, .system)
        XCTAssertNil(AppTheme(selection: effectiveFreeTheme))
        XCTAssertNil(AppIconPalette.resolve(selection: effectiveFreeTheme, followsTheme: true,
                                            systemColorScheme: .light).alternateName)
        XCTAssertEqual(theme.storedValue, saved)

        let effectivePaidTheme = theme.effective(canUseCustomTheme: paid.canUseCustomTheme)
        XCTAssertEqual(effectivePaidTheme, theme)
        XCTAssertEqual(AppIconPalette.resolve(selection: effectivePaidTheme, followsTheme: true,
                                              systemColorScheme: .light), .mint)
    }

    func testLanguageCodes_preservesAllSupportedIdentifiers() {
        let supported = ["ja", "en", "ko", "zh-Hans", "zh-Hant", "de", "fr", "es", "pt-BR", "th", "it", "vi", "id"]
        for identifier in supported {
            XCTAssertEqual(AuthService.normalizedLanguageCode(identifier), identifier, identifier)
        }
    }

    func testLanguageVariants_normalizeToAppLocalesOrFallBackToEnglish() {
        let variants = [
            "ja-JP": "ja", "en-GB": "en", "ko-KR": "ko",
            "zh-CN": "zh-Hans", "zh-TW": "zh-Hant", "zh-HK": "zh-Hant", "zh-MO": "zh-Hant",
            "zh-Hans-HK": "zh-Hans", "ZH_HANT": "zh-Hant",
            "de-AT": "de", "fr-CA": "fr", "fr-HK": "fr", "es-MX": "es",
            "pt": "pt-BR", "pt-br": "pt-BR", "pt-PT": "pt-BR", " PT_br ": "pt-BR",
            "th-TH": "th", "it-IT": "it", "vi-VN": "vi", "id-ID": "id",
            "unknown": "en", "ru-HK": "en", "jargon": "en", "": "en"
        ]
        for (identifier, expected) in variants {
            XCTAssertEqual(AuthService.normalizedLanguageCode(identifier), expected, identifier)
        }
    }

    private func assertPremiumFeatures(in policy: MonetizationPolicy, unlocked: Bool, country: String) {
        XCTAssertEqual(policy.isPremiumUnlocked, unlocked, country)
        XCTAssertEqual(policy.canUseHabitGrass, unlocked, country)
        XCTAssertEqual(policy.canUseReviewMap, unlocked, country)
        XCTAssertEqual(policy.canUseDiaryLocation, unlocked, country)
        XCTAssertEqual(policy.canUseLetters, unlocked, country)
        XCTAssertEqual(policy.canUseWallpaperCalendar, unlocked, country)
        XCTAssertEqual(policy.canUseWidgets, unlocked, country)
        XCTAssertEqual(policy.canUseCustomTheme, unlocked, country)
        XCTAssertEqual(policy.canUseDiaryVideo, unlocked, country)
        XCTAssertEqual(policy.canAddHabit(activeHabitCount: 100), unlocked, country)
        XCTAssertEqual(policy.canAddCountdown(currentCount: 100), unlocked, country)
        XCTAssertEqual(policy.activeHabitLimit, unlocked ? nil : 3, country)
        XCTAssertEqual(policy.anniversaryLimit, unlocked ? nil : 1, country)
        XCTAssertNil(policy.diaryPhotoLimit, country)
    }
}
