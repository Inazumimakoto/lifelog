//
//  MonetizationService.swift
//  lifelog
//
//  Created by Codex on 2026/02/06.
//

import Foundation
import Combine
import StoreKit
import WidgetKit

enum SharedPremiumAccess {
    static let storageKey = "monetization.isPremiumUnlockedForSharedSurfaces"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: PersistenceController.appGroupIdentifier) ?? .standard
    }

    static var isUnlocked: Bool {
        defaults.object(forKey: storageKey) as? Bool ?? false
    }

    @discardableResult
    static func updateUnlocked(_ unlocked: Bool) -> Bool {
        guard isUnlocked != unlocked else { return false }
        defaults.set(unlocked, forKey: storageKey)
        return true
    }
}

@MainActor
final class MonetizationService: ObservableObject {
    static let shared = MonetizationService()
    nonisolated static let productionLastConfirmedStorefrontCountryCodeKey = "monetization.lastConfirmedStorefrontCountryCode"
    nonisolated static let sandboxLastConfirmedStorefrontCountryCodeKey = "monetization.sandbox.lastConfirmedStorefrontCountryCode"

    nonisolated static var isSandboxReceiptEnvironment: Bool {
        Bundle.main.appStoreReceiptURL?.lastPathComponent == "sandboxReceipt"
    }

    nonisolated static func storefrontCountryCodeStorageKey(isSandbox: Bool) -> String {
        isSandbox ? sandboxLastConfirmedStorefrontCountryCodeKey : productionLastConfirmedStorefrontCountryCodeKey
    }

    nonisolated static var lastConfirmedStorefrontCountryCodeKey: String {
        storefrontCountryCodeStorageKey(isSandbox: isSandboxReceiptEnvironment)
    }

    private static var storefrontDefaults: UserDefaults {
        UserDefaults(suiteName: PersistenceController.appGroupIdentifier) ?? .standard
    }

    private let subscriptionProductIDs: Set<String> = [
        "com.inazumimakoto.lifelify.premium.monthly",
        "com.inazumimakoto.lifelify.premium.yearly"
    ]
    private let lifetimeProductID = "com.inazumimakoto.lifelify.premium.lifetime"
    private var allPremiumProductIDs: Set<String> {
        var ids = subscriptionProductIDs
        ids.insert(lifetimeProductID)
        return ids
    }

    private var transactionUpdatesTask: _Concurrency.Task<Void, Never>?
    private var subscriptionUpdatesTask: _Concurrency.Task<Void, Never>?
    private var storefrontUpdatesTask: _Concurrency.Task<Void, Never>?
    private var accessResolutionTask: _Concurrency.Task<Void, Never>?
    private var storeKitStorefrontCountryCode: String?
    private var storeKitStorefrontID: String?
    private var storefrontRevision = 0
    private var productLoadGeneration = 0
    private var entitlementRefreshGeneration = 0
    private var appliedEntitlementRefreshGeneration = 0
    private var verifiedPremiumEntitlement = false

    @Published private var storefrontCountryCode = MonetizationService.fallbackStorefrontCountryCode() {
        didSet { syncSharedPremiumAccessIfNeeded() }
    }
    @Published private var storefrontID: String? = SKPaymentQueue.default().storefront?.identifier {
        didSet { syncSharedPremiumAccessIfNeeded() }
    }
    @Published private(set) var hasPremiumEntitlement = false {
        didSet { syncSharedPremiumAccessIfNeeded() }
    }
    @Published private(set) var hasResolvedAccess = MonetizationService.billingDisabled {
        didSet { syncSharedPremiumAccessIfNeeded() }
    }
    @Published private(set) var availableProducts: [Product] = []
    @Published private(set) var isLoadingProducts: Bool = false
    @Published private(set) var hasLoadedProducts = false
    @Published private(set) var productLoadErrorMessage: String?
    @Published var errorMessage: String?

    let freeHabitLimit = MonetizationPolicy.freeHabitLimit
    let freeCountdownLimit = MonetizationPolicy.freeCountdownLimit

#if DEBUG
    private let debugStorefrontCountryCodeKey = "debug.monetization.storefrontCountryCode"
    private let debugForcePremiumEntitlementKey = "debug.monetization.forcePremiumEntitlement"
#endif

    var isJapanStorefront: Bool {
        MonetizationPolicy.isJapanStorefront(countryCode: storefrontCountryCode, storefrontID: effectiveStorefrontID)
    }

    private var effectiveStorefrontID: String? {
#if DEBUG
        if debugStorefrontCountryCode != nil { return nil }
#endif
        return storefrontID
    }

    private static var billingDisabled: Bool {
#if DEBUG && targetEnvironment(simulator)
        if ASOScreenshotShowcase.isEnabled { return true }
#endif
        return MonetizationPolicy.isBillingTemporarilyDisabled
    }

    var isBillingDisabled: Bool {
        Self.billingDisabled
    }

    private var canSyncSharedPremiumAccess: Bool {
#if DEBUG
        if debugStorefrontCountryCode != nil || debugForcePremiumEntitlement { return true }
#endif
        return hasResolvedAccess
    }

    var isPremiumUnlocked: Bool {
        policy.isPremiumUnlocked
    }

    private var policy: MonetizationPolicy {
        MonetizationPolicy(billingDisabled: isBillingDisabled,
                           storefrontCountryCode: storefrontCountryCode,
                           storefrontID: effectiveStorefrontID,
                           hasPremiumEntitlement: hasPremiumEntitlement)
    }

    var canUseHabitGrass: Bool {
        policy.canUseHabitGrass
    }

    var canUseReviewMap: Bool {
        policy.canUseReviewMap
    }

    var canUseDiaryLocation: Bool {
        policy.canUseDiaryLocation
    }

    var canUseLetters: Bool {
        policy.canUseLetters
    }

    var canUseWallpaperCalendar: Bool {
        policy.canUseWallpaperCalendar
    }

    var canUseWidgets: Bool {
        policy.canUseWidgets
    }

    var canUseCustomTheme: Bool {
        policy.canUseCustomTheme
    }

    var canUseDiaryVideo: Bool {
        policy.canUseDiaryVideo
    }

    var diaryPhotoLimit: Int? {
        policy.diaryPhotoLimit
    }

    private init() {
#if DEBUG
        storefrontCountryCode = debugStorefrontCountryCode ?? storefrontCountryCode
        hasPremiumEntitlement = debugForcePremiumEntitlement
#endif
        if canSyncSharedPremiumAccess { syncSharedPremiumAccessIfNeeded() }
        guard !isBillingDisabled else { return }
        startTransactionListener()
        startSubscriptionListener()
        startStorefrontListener()
        _Concurrency.Task {
            await refreshStatus()
        }
    }

    deinit {
        transactionUpdatesTask?.cancel()
        subscriptionUpdatesTask?.cancel()
        storefrontUpdatesTask?.cancel()
        accessResolutionTask?.cancel()
    }

    func refreshStatus() async {
        guard !isBillingDisabled else { return }
        await refreshAccess()
        guard !_Concurrency.Task.isCancelled else { return }
        await loadProductsIfNeeded(force: false)
    }

    func resolveAccessIfNeeded() async {
        guard !hasResolvedAccess else { return }
        await refreshAccess()
    }

    private func refreshAccess() async {
        if let accessResolutionTask {
            await accessResolutionTask.value
            return
        }

        let task = _Concurrency.Task { [weak self] in
            guard let self else { return }
            defer { accessResolutionTask = nil }

            let revision = storefrontRevision
            let currentStorefront = await Storefront.current
            guard !_Concurrency.Task.isCancelled else { return }
            // An update received during the lookup is newer than this snapshot.
            if revision == storefrontRevision {
                if let currentStorefront, !currentStorefront.countryCode.isEmpty {
                    recordStoreKitStorefront(countryCode: currentStorefront.countryCode, id: currentStorefront.id)
                } else {
                    updateStorefrontCountryCode()
                }
            }
            await refreshEntitlements()
            guard !_Concurrency.Task.isCancelled else { return }
            if !hasResolvedAccess { hasResolvedAccess = true }
        }
        accessResolutionTask = task
        await task.value
    }

    func canAddHabit(activeHabitCount: Int) -> Bool {
        policy.canAddHabit(activeHabitCount: activeHabitCount)
    }

    func canAddCountdown(currentCount: Int) -> Bool {
        policy.canAddCountdown(currentCount: currentCount)
    }

    func habitLimitMessage() -> String {
        String(localized: "無料プランでは習慣は\(freeHabitLimit)件までです。プレミアムで無制限になります。")
    }

    func countdownLimitMessage() -> String {
        String(localized: "無料プランではカウントダウンは\(freeCountdownLimit)件までです。プレミアムで無制限になります。")
    }

    func diaryLocationMessage() -> String {
        String(localized: "日記の場所保存はプレミアム機能です。")
    }

    func reviewMapMessage() -> String {
        String(localized: "振り返りカレンダーの地図表示はプレミアム機能です。")
    }

    func lettersMessage() -> String {
        String(localized: "手紙機能はプレミアム機能です。")
    }

    func habitGrassMessage() -> String {
        String(localized: "習慣の草表示はプレミアム機能です。")
    }

    func wallpaperCalendarMessage() -> String {
        String(localized: "ロック画面カレンダーはプレミアム機能です。")
    }

    func widgetsMessage() -> String {
        String(localized: "ウィジェットはプレミアム機能です。")
    }

    func loadProductsIfNeeded(force: Bool) async {
        guard !isBillingDisabled, !isJapanStorefront, !isLoadingProducts,
              force || !hasLoadedProducts else { return }
        let generation = productLoadGeneration
        isLoadingProducts = true
        productLoadErrorMessage = nil
        defer {
            if generation == productLoadGeneration { isLoadingProducts = false }
        }

        do {
            let products = try await Product.products(for: Array(allPremiumProductIDs))
            guard generation == productLoadGeneration, !_Concurrency.Task.isCancelled else { return }
            availableProducts = sortProducts(products)
            hasLoadedProducts = !products.isEmpty
        } catch {
            guard generation == productLoadGeneration, !_Concurrency.Task.isCancelled else { return }
            productLoadErrorMessage = String(localized: "プラン情報の取得に失敗しました。時間をおいて再試行してください。")
        }
    }

    func purchase(_ product: Product) async -> Bool {
        if isBillingDisabled {
            return true
        }
        guard !isJapanStorefront else { return false }
        errorMessage = nil

        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                let transaction = try verify(verification)
                await processVerifiedTransaction(transaction)
                return isPremiumUnlocked
            case .pending:
                errorMessage = String(localized: "購入は保留中です。承認後に有効化されます。")
                return false
            case .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            errorMessage = String(localized: "購入に失敗しました。通信状態を確認して再試行してください。")
            return false
        }
    }

    func restorePurchases() async -> Bool {
        if isBillingDisabled {
            return true
        }
        errorMessage = nil

        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if !verifiedPremiumEntitlement {
                errorMessage = String(localized: "復元できる購入が見つかりませんでした。")
            }
            return verifiedPremiumEntitlement
        } catch {
            errorMessage = String(localized: "購入の復元に失敗しました。しばらくして再試行してください。")
            return false
        }
    }

    private static func fallbackStorefrontCountryCode() -> String {
        fallbackStorefrontCountryCode(paymentQueueCountryCode: SKPaymentQueue.default().storefront?.countryCode,
                                      defaults: storefrontDefaults,
                                      storageKey: lastConfirmedStorefrontCountryCodeKey,
                                      localeRegionCode: Locale.current.region?.identifier)
    }

    static func fallbackStorefrontCountryCode(paymentQueueCountryCode: String?, defaults: UserDefaults,
                                             storageKey: String = lastConfirmedStorefrontCountryCodeKey,
                                             localeRegionCode: String?) -> String {
        if let code = paymentQueueCountryCode, !code.isEmpty {
            defaults.set(code, forKey: storageKey)
            return code
        }
        if let code = defaults.string(forKey: storageKey), !code.isEmpty {
            return code
        }
        return localeRegionCode ?? "JP"
    }

    private func recordStoreKitStorefront(countryCode: String, id: String?) {
        storeKitStorefrontCountryCode = countryCode
        storeKitStorefrontID = id
        Self.storefrontDefaults.set(countryCode, forKey: Self.lastConfirmedStorefrontCountryCodeKey)
        updateStorefrontCountryCode()
    }

    private func updateStorefrontCountryCode() {
        let actualCountryCode = storeKitStorefrontCountryCode ?? Self.fallbackStorefrontCountryCode()
        let actualStorefrontID = storeKitStorefrontID ?? SKPaymentQueue.default().storefront?.identifier
#if DEBUG
        let effectiveCountryCode = debugStorefrontCountryCode ?? actualCountryCode
#else
        let effectiveCountryCode = actualCountryCode
#endif
        let countryChanged = effectiveCountryCode != storefrontCountryCode
        let idChanged = actualStorefrontID != storefrontID
        guard countryChanged || idChanged else { return }
        if countryChanged {
            storefrontCountryCode = effectiveCountryCode
        }
        if idChanged {
            storefrontID = actualStorefrontID
        }
        productLoadGeneration += 1
        availableProducts = []
        hasLoadedProducts = false
        isLoadingProducts = false
        productLoadErrorMessage = nil
    }

    private func processVerifiedTransaction(_ transaction: Transaction) async {
        if transaction.revocationDate == nil, allPremiumProductIDs.contains(transaction.productID) {
            // A refresh that started before this transaction must not undo its grant.
            appliedEntitlementRefreshGeneration = entitlementRefreshGeneration
            verifiedPremiumEntitlement = true
            updatePremiumEntitlement()
        }
        await refreshEntitlements()
        await transaction.finish()
    }

    private func refreshEntitlements() async {
        guard !_Concurrency.Task.isCancelled else { return }
        entitlementRefreshGeneration += 1
        let generation = entitlementRefreshGeneration

        var premium = false
        for await entitlement in Transaction.currentEntitlements {
            guard case .verified(let transaction) = entitlement else { continue }
            if allPremiumProductIDs.contains(transaction.productID) {
                premium = true
                break
            }
        }
        guard generation > appliedEntitlementRefreshGeneration, !_Concurrency.Task.isCancelled else { return }
        appliedEntitlementRefreshGeneration = generation
        verifiedPremiumEntitlement = premium
        updatePremiumEntitlement()
    }

    private func updatePremiumEntitlement() {
#if DEBUG
        let premium = verifiedPremiumEntitlement || debugForcePremiumEntitlement
#else
        let premium = verifiedPremiumEntitlement
#endif
        if hasPremiumEntitlement != premium { hasPremiumEntitlement = premium }
    }

    private func sortProducts(_ products: [Product]) -> [Product] {
        products.sorted { lhs, rhs in
            if lhs.type == .autoRenewable && rhs.type != .autoRenewable {
                return true
            }
            if lhs.type != .autoRenewable && rhs.type == .autoRenewable {
                return false
            }
            return decimalNumber(from: lhs.price).compare(decimalNumber(from: rhs.price)) == .orderedAscending
        }
    }

    private func decimalNumber(from decimal: Decimal) -> NSDecimalNumber {
        NSDecimalNumber(decimal: decimal)
    }

    private func verify<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safe):
            return safe
        case .unverified:
            throw MonetizationError.unverifiedTransaction
        }
    }

    private func syncSharedPremiumAccessIfNeeded() {
        guard canSyncSharedPremiumAccess else { return }
        if SharedPremiumAccess.updateUnlocked(isPremiumUnlocked) {
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    private func startTransactionListener() {
        transactionUpdatesTask = _Concurrency.Task { [weak self] in
            for await update in Transaction.updates {
                guard let self else { return }
                if case .verified(let transaction) = update, allPremiumProductIDs.contains(transaction.productID) {
                    await processVerifiedTransaction(transaction)
                }
            }
        }
    }

    private func startSubscriptionListener() {
        subscriptionUpdatesTask = _Concurrency.Task { [weak self] in
            for await status in Product.SubscriptionInfo.Status.updates {
                guard let self else { return }
                if case .verified(let transaction) = status.transaction, subscriptionProductIDs.contains(transaction.productID) {
                    await refreshEntitlements()
                }
            }
        }
    }

    private func startStorefrontListener() {
        storefrontUpdatesTask = _Concurrency.Task { [weak self] in
            for await storefront in Storefront.updates {
                guard let self else { return }
                guard !storefront.countryCode.isEmpty else { continue }
                storefrontRevision += 1
                recordStoreKitStorefront(countryCode: storefront.countryCode, id: storefront.id)
                _Concurrency.Task { await self.loadProductsIfNeeded(force: false) }
            }
        }
    }
}

private enum MonetizationError: Error {
    case unverifiedTransaction
}

#if DEBUG
extension MonetizationService {
    var debugStorefrontCountryCode: String? {
        get {
            let value = UserDefaults.standard.string(forKey: debugStorefrontCountryCodeKey)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .uppercased()
            guard let value, value.isEmpty == false else { return nil }
            return value
        }
        set {
            let normalized = newValue?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .uppercased()
            if let normalized, normalized.isEmpty == false {
                UserDefaults.standard.set(normalized, forKey: debugStorefrontCountryCodeKey)
            } else {
                UserDefaults.standard.removeObject(forKey: debugStorefrontCountryCodeKey)
            }
        }
    }

    var debugForcePremiumEntitlement: Bool {
        get { UserDefaults.standard.bool(forKey: debugForcePremiumEntitlementKey) }
        set { UserDefaults.standard.set(newValue, forKey: debugForcePremiumEntitlementKey) }
    }

    func applyDebugStorefrontCountryCode(_ code: String?) {
        objectWillChange.send()
        debugStorefrontCountryCode = code
        updateStorefrontCountryCode()
        syncSharedPremiumAccessIfNeeded()
        _Concurrency.Task {
            await loadProductsIfNeeded(force: false)
        }
    }

    func applyDebugForcePremiumEntitlement(_ enabled: Bool) {
        objectWillChange.send()
        debugForcePremiumEntitlement = enabled
        updatePremiumEntitlement()
        syncSharedPremiumAccessIfNeeded()
    }
}
#endif
