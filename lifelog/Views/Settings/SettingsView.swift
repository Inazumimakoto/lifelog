//
//  SettingsView.swift
//  lifelog
//
//  Created by Codex on 2025/12/06.
//

import SwiftUI
import MessageUI
import StoreKit
import WidgetKit

struct SettingsView: View {
    private let openWallpaperCalendarOnAppear: Bool

    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var monetization = MonetizationService.shared
    @ObservedObject private var appLockService = AppLockService.shared
    @State private var showMailComposer = false
    @State private var showMailErrorAlert = false
    @State private var showAppLockUnavailableAlert = false
    @State private var showCalendarSettings = false
    @State private var showWallpaperCalendarSettings = false
    @State private var showNotificationSettings = false
    @State private var showHelp = false
    @State private var reviewSelection: YearInReviewSelection?
    @State private var openingReview = false
    @State private var showLetterList = false
    @State private var showLetterSharing = false
    @AppStorage("isDiaryTextHidden") private var isDiaryTextHidden: Bool = false
    @AppStorage("requiresDiaryOpenAuthentication") private var requiresDiaryOpenAuthentication: Bool = false
    @AppStorage("isMemoTextHidden") private var isMemoTextHidden: Bool = false
    @AppStorage("requiresMemoOpenAuthentication") private var requiresMemoOpenAuthentication: Bool = false
    @AppStorage("githubUsername") private var githubUsername: String = ""
    @AppStorage(CalendarWeekStart.storageKey, store: CalendarWeekStart.defaults)
    private var calendarWeekStartRawValue = CalendarWeekStart.sunday.rawValue
    @State private var githubPAT: String = ""
    @State private var showPATHelp = false
    @State private var showPaywall = false
    @State private var premiumAlertMessage: String?
    @State private var showManageSubscriptions = false
    @State private var isRestoringPurchases = false
    @State private var restorePurchasesError: String?
    @State private var currentStorageSize: Int64 = 0
    @State private var didHandleInitialWallpaperCalendarNavigation = false
    @State private var showStartupDiagnostics = false
#if DEBUG
    private let debugAutomaticStorefront = "AUTO"
    @AppStorage(WallpaperCalendarAnnouncementState.hasSeenKey) private var hasSeenWallpaperCalendarAnnouncement = false
    @State private var showWallpaperCalendarAnnouncementDebug = false
#endif
    @ObservedObject private var githubService = GitHubService.shared
    
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    /// アプリロックのトグル。認証手段のない端末でオンにすると
    /// fail-open により「ロックしたつもりで素通し」になるため、
    /// オン操作だけを弾いて理由をアラートで伝える(オフは常に許可)。
    private var appLockToggleBinding: Binding<Bool> {
        Binding(
            get: { appLockService.isAppLockEnabled },
            set: { newValue in
                if newValue && appLockService.isDeviceAuthAvailable == false {
                    showAppLockUnavailableAlert = true
                } else {
                    appLockService.isAppLockEnabled = newValue
                }
            }
        )
    }

    init(openWallpaperCalendarOnAppear: Bool = false) {
        self.openWallpaperCalendarOnAppear = openWallpaperCalendarOnAppear
    }
    
    var body: some View {
        Form {
            if !monetization.isJapanStorefront {
                premiumSection
            }
            calendarSettingsSection
            appSettingsSection
            
            // ストレージ
            Section {
                NavigationLink {
                    StoreRecoveryView()
                } label: {
                    Label {
                        Text("recovery.title", tableName: "StoreRecovery")
                    } icon: {
                        Image(systemName: "clock.arrow.circlepath")
                    }
                }
                .foregroundStyle(.primary)

                NavigationLink {
                    PhotoStorageSettingsView()
                } label: {
                    HStack {
                        Label("photoStorage.title", systemImage: "photo.on.rectangle.angled")
                        Spacer()
                        if currentStorageSize > 0 {
                            Text(ByteCountFormatter.string(fromByteCount: currentStorageSize, countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .foregroundStyle(.primary)
            } header: {
                Text("ストレージ")
            } footer: {
                Text("photoStorage.settings.summary")
            }
            
            // ヘルプ
            Section("ヘルプ") {
                Button {
                    showHelp = true
                } label: {
                    HStack {
                        Label("使い方", systemImage: "questionmark.circle.fill")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
            }
            
            // 外部リンク
            Section {
                Button {
                    // lifelogのアプリ設定を開く（位置情報・カレンダー等）
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Label("lifelifyの権限設定", systemImage: "gearshape.fill")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                
                Button {
                    // ヘルスケアアプリを直接開く
                    if let url = URL(string: "x-apple-health://") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Label("ヘルスケアアプリを開く", systemImage: "heart.fill")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                
                Button {
                    ReviewRequestManager.shared.requestReviewManually()
                } label: {
                    HStack {
                        Label("このアプリを応援する", systemImage: "star.fill")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                
                Button {
                    if MFMailComposeViewController.canSendMail() {
                        showMailComposer = true
                    } else {
                        showMailErrorAlert = true
                    }
                } label: {
                    HStack {
                        Label("ご意見・不具合報告", systemImage: "envelope.fill")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                
                Link(destination: URL(string: "https://inazumimakoto.github.io/lifelog-support/")!) {
                    HStack {
                        Label("プライバシーポリシー", systemImage: "lock.shield.fill")
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                
                Link(destination: URL(string: "https://github.com/Inazumimakoto/lifelog")!) {
                    HStack {
                        Label("ソースコード", systemImage: "chevron.left.forwardslash.chevron.right")
                        Spacer()
                        Text("MIT License")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
            } header: {
                Text("外部リンク")
            } footer: {
                Text("タップすると外部アプリやウェブサイトが開きます")
            }
            
            Section {
                Text("バージョン \(appVersion)")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .listRowBackground(Color.clear)
            
            // ひみつの機能（一番下に配置）
            Section("ひみつの機能 🤫") {
                Button {
                    _Concurrency.Task { await openYearInReview() }
                } label: {
                    HStack {
                        Label(YearInReviewL10n.title.text, systemImage: "book.pages.fill")
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                .disabled(openingReview)

                Button {
                    openLetterFeatureIfNeeded { showLetterList = true }
                } label: {
                    HStack {
                        Label("未来への手紙", systemImage: "envelope.fill")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
                
                Button {
                    openLetterFeatureIfNeeded { showLetterSharing = true }
                } label: {
                    HStack {
                        Label("大切な人への手紙", systemImage: "envelope.badge.person.crop")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
            }
            
            // 開発者向け
            Section {
                HStack {
                    Label("GitHubユーザー名", systemImage: "chevron.left.forwardslash.chevron.right")
                    Spacer()
                    TextField("username", text: $githubUsername)
                        .textContentType(.username)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.secondary)
                }
                
                HStack {
                    Label("Personal Access Token", systemImage: "key.fill")
                    
                    Button {
                        showPATHelp = true
                    } label: {
                        Image(systemName: "questionmark.circle")
                            .foregroundStyle(Color.accentColor)
                    }
                    .buttonStyle(.plain)
                    
                    Spacer()
                    
                    SecureField("未設定", text: $githubPAT)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(.secondary)
                        .onChange(of: githubPAT) { _, newValue in
                            if !newValue.isEmpty {
                                githubService.savePAT(newValue)
                            }
                        }
                }
                
                if githubService.getPAT() != nil {
                    Button(role: .destructive) {
                        githubService.deletePAT()
                        githubPAT = ""
                    } label: {
                        Label("PATを削除", systemImage: "trash")
                    }
                }

                if StartupProfiler.isDiagnosticsAvailable {
                    Button {
                        showStartupDiagnostics = true
                    } label: {
                        HStack {
                            Label("起動時間レポート", systemImage: "stopwatch")
                            Spacer()
                            Text(StartupProfiler.shared.totalInteractiveSummary)
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .foregroundStyle(.primary)
                }

#if DEBUG
                Button(YearInReviewL10n.resetBanner.text) { YearInReviewBannerStore().resetAll() }

                Button {
                    showWallpaperCalendarAnnouncementDebug = true
                } label: {
                    Label("ロック画面カレンダー告知を表示", systemImage: "rectangle.stack.badge.play")
                }

                Button {
                    hasSeenWallpaperCalendarAnnouncement = false
                } label: {
                    Label("ロック画面カレンダー告知を未読に戻す", systemImage: "arrow.counterclockwise")
                }

                Picker("課金テスト国", selection: debugStorefrontSelectionBinding) {
                    Text("自動").tag(debugAutomaticStorefront)
                    Text("日本 (JP)").tag("JP")
                    Text("米国 (US)").tag("US")
                    Text("英国 (GB)").tag("GB")
                    if let code = monetization.debugStorefrontCountryCode, !["JP", "US", "GB"].contains(code) {
                        Text(verbatim: code).tag(code)
                    }
                }

                Toggle("プレミアム強制ON", isOn: debugForcePremiumBinding)

                Text("Debugビルド専用。日本にいても海外/課金状態のUIを即テストできます。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
#endif
            } header: {
                Text("開発者向け 🧑‍💻")
            } footer: {
                Text("PATを設定すると正確なコントリビューション数が取得できます")
            }
        }
        .appThemeBackground()
        .navigationTitle("設定")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: isDiaryTextHidden) { _, newValue in
            if newValue == false {
                requiresDiaryOpenAuthentication = false
            }
        }
        .onChange(of: isMemoTextHidden) { _, newValue in
            if newValue == false {
                requiresMemoOpenAuthentication = false
            }
        }
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("閉じる") {
                    dismiss()
                }
            }
        }
        .fullScreenCover(item: $reviewSelection) { selection in
            YearInReviewStoryView(store: store, initialYear: selection.year).environmentObject(store)
        }
        .sheet(isPresented: $showMailComposer) {
            MailComposerView(
                subject: "lifelifyご意見・不具合報告",
                recipients: ["inazumimakoto@gmail.com"], // 実際のサポートアドレスに変更する
                body: "\n\n\nデバイス: \(UIDevice.current.model)\niOSバージョン: \(UIDevice.current.systemVersion)\nアプリバージョン: \(appVersion)"
            )
        }
        .alert("メールアカウントが設定されていません", isPresented: $showMailErrorAlert) {
            Button("OK") { }
        } message: {
            Text("メールアプリでアカウントを設定するか、inazumimakoto@gmail.com まで直接ご連絡ください。")
        }
        .alert("GitHub Personal Access Token", isPresented: $showPATHelp) {
            Button("閉じる") { }
            Button("GitHubを開く") {
                if let url = URL(string: "https://github.com/settings/tokens/new?description=lifelog&scopes=read:user") {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text("""
            1. GitHubにログイン
            2. Settings → Developer settings → Personal access tokens → Tokens (classic)
            3. Generate new token (classic)
            4. Expiration: 任意
            5. Scope: read:user にチェック
            6. 生成されたトークンをコピー
            7. このアプリに貼り付け
            """)
        }
        .sheet(isPresented: $showCalendarSettings) {
            NavigationStack {
                CalendarCategorySettingsView(store: store)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("閉じる") {
                                showCalendarSettings = false
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showWallpaperCalendarSettings) {
            NavigationStack {
                WallpaperCalendarSettingsView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("閉じる") {
                                showWallpaperCalendarSettings = false
                            }
                        }
                    }
            }
        }
#if DEBUG
        .modifier(DebugWallpaperCalendarAnnouncementOverlayModifier(
            isPresented: $showWallpaperCalendarAnnouncementDebug,
            openWallpaperCalendarSettings: {
                openWallpaperCalendarFeatureIfNeeded {
                    showWallpaperCalendarSettings = true
                }
            }
        ))
#endif
        .sheet(isPresented: $showStartupDiagnostics) {
            StartupDiagnosticsView()
        }
        .sheet(isPresented: $showNotificationSettings) {
            NotificationSettingsSheet(isPresented: $showNotificationSettings)
        }
        .sheet(isPresented: $showHelp) {
            HelpView()
        }
        .sheet(isPresented: $showLetterList) {
            NavigationStack {
                LetterListView()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("閉じる") {
                                showLetterList = false
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showLetterSharing) {
            LetterSharingView()
        }
        .sheet(isPresented: $showPaywall) {
            PremiumPaywallView()
        }
        .manageSubscriptionsSheet(isPresented: $showManageSubscriptions)
        .alert("お知らせ", isPresented: Binding(
            get: { restorePurchasesError != nil },
            set: { if !$0 { restorePurchasesError = nil } }
        )) {
            Button("OK") { }
        } message: {
            Text(restorePurchasesError ?? "")
        }
        .alert("プレミアム機能", isPresented: Binding(
            get: { premiumAlertMessage != nil },
            set: { if $0 == false { premiumAlertMessage = nil } }
        )) {
            Button("プランを見る") {
                showPaywall = true
            }
            Button("あとで", role: .cancel) { }
        } message: {
            Text(premiumAlertMessage ?? "")
        }
        .onAppear {
            currentStorageSize = PhotoStorage.totalStorageSize()
            openInitialWallpaperCalendarSettingsIfNeeded()
        }
        .onChange(of: calendarWeekStartRawValue) { _, _ in
            WidgetCenter.shared.reloadTimelines(ofKind: "ScheduleWidget")
        }
    }

    private var calendarSettingsSection: some View {
        Section("カレンダー") {
            Picker(selection: $calendarWeekStartRawValue) {
                ForEach(CalendarWeekStart.allCases) { weekStart in
                    Text(weekStart.title).tag(weekStart.rawValue)
                }
            } label: {
                Label("calendar.weekStart.title", systemImage: "calendar")
                    .foregroundStyle(.primary)
            }

            NavigationLink {
                CalendarDisplaySettingsView()
            } label: {
                Label("calendar.display.title", systemImage: "textformat.size")
                    .foregroundStyle(.primary)
            }

            NavigationLink {
                CalendarCategoryManagementView(store: store)
            } label: {
                Label("calendar.categories.title", systemImage: "tag")
                    .foregroundStyle(.primary)
            }

            Button {
                showCalendarSettings = true
            } label: {
                HStack {
                    Label("カレンダー連携", systemImage: "arrow.triangle.2.circlepath")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)

            Button {
                openWallpaperCalendarFeatureIfNeeded {
                    showWallpaperCalendarSettings = true
                }
            } label: {
                HStack {
                    Label("ロック画面カレンダー", systemImage: "rectangle.stack.fill")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
        }
    }

    private var appSettingsSection: some View {
        Section("アプリ設定") {
            NavigationLink {
                AppThemeSettingsView()
            } label: {
                Label("appTheme.title", systemImage: "paintpalette")
                    .foregroundStyle(.primary)
            }

            Toggle(isOn: appLockToggleBinding) {
                Label("アプリロック", systemImage: "lock.fill")
                    .foregroundStyle(.primary)
            }
            .alert("アプリロックを有効にできません", isPresented: $showAppLockUnavailableAlert) {
                Button("OK") { }
            } message: {
                Text("この端末にはパスコードまたはFace ID / Touch IDが設定されていません。iOSの「設定」でパスコードを設定してからお試しください。")
            }

            if appLockService.isAppLockEnabled && appLockService.isDeviceAuthAvailable == false {
                // パスコードを後から外した既存ユーザー向けの警告。
                // 締め出し防止のため認証はfail-openのままなので、
                // 「ロックが効いていない」ことを明示する
                Label("端末にパスコードが未設定のため、アプリロックは現在機能していません", systemImage: "exclamationmark.triangle.fill")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }

            Toggle(isOn: $isDiaryTextHidden) {
                Label("日記本文を非表示", systemImage: "eye.slash")
                    .foregroundStyle(.primary)
            }

            if isDiaryTextHidden {
                Toggle(isOn: $requiresDiaryOpenAuthentication) {
                    Label("日記を開くときに認証", systemImage: "lock.shield")
                        .foregroundStyle(.primary)
                }
            }

            Toggle(isOn: $isMemoTextHidden) {
                Label("メモ本文を非表示", systemImage: "eye.slash")
                    .foregroundStyle(.primary)
            }

            if isMemoTextHidden {
                Toggle(isOn: $requiresMemoOpenAuthentication) {
                    Label("メモを開くときに認証", systemImage: "lock.shield")
                        .foregroundStyle(.primary)
                }
            }
            
            Button {
                showNotificationSettings = true
            } label: {
                HStack {
                    Label("通知設定", systemImage: "bell.fill")
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.secondary)
                }
            }
            .foregroundStyle(.primary)
        }
    }

    private var premiumSection: some View {
        Section("lifelify Premium") {
            if monetization.isPremiumUnlocked {
                Label("プレミアムが有効です", systemImage: "checkmark.seal.fill")
                Button("サブスクリプションを管理") {
                    showManageSubscriptions = true
                }
                Button {
                    _Concurrency.Task { await restorePremiumPurchases() }
                } label: {
                    HStack {
                        Text("購入を復元")
                        if isRestoringPurchases { ProgressView() }
                    }
                }
                .disabled(isRestoringPurchases)
            } else {
                Button("プレミアムプランを見る") { showPaywall = true }
            }
        }
    }

    private func restorePremiumPurchases() async {
        guard !isRestoringPurchases else { return }
        isRestoringPurchases = true
        defer { isRestoringPurchases = false }
        if await monetization.restorePurchases() {
            ToastManager.shared.show(emoji: "✓", message: String(localized: "購入を復元しました。"))
        } else {
            restorePurchasesError = monetization.errorMessage
        }
    }

    private func openYearInReview() async {
        guard !openingReview else { return }
        openingReview = true
        defer { openingReview = false }
        if isDiaryTextHidden && requiresDiaryOpenAuthentication {
            guard await appLockService.authenticateForSensitiveAction(reason: YearInReviewL10n.authenticate.text) else { return }
        }
        await store.loadRemainingHistoryIncrementally()
        let today = Date()
        let calendar = YearInReviewPeriod.civilCalendar(from: .current)
        let loader = YearInReviewDataLoader()
        var years = loader.availableYears(store: store, referenceDate: today, calendar: calendar)
        let seasonal = YearInReviewBannerPolicy.seasonalTargetYear(for: today, calendar: calendar)
        if let seasonal, !years.contains(seasonal),
           await loader.hasYearData(seasonal, store: store, referenceDate: today, calendar: calendar) {
            years.append(seasonal)
        }
        let year = seasonal.flatMap { years.contains($0) ? $0 : nil }
            ?? years.first ?? calendar.component(.year, from: today)
        reviewSelection = YearInReviewSelection(year: year)
    }

    private func openLetterFeatureIfNeeded(_ openAction: () -> Void) {
        guard monetization.canUseLetters else {
            premiumAlertMessage = monetization.lettersMessage()
            return
        }
        openAction()
    }

    private func openWallpaperCalendarFeatureIfNeeded(_ openAction: () -> Void) {
        guard monetization.canUseWallpaperCalendar else {
            premiumAlertMessage = monetization.wallpaperCalendarMessage()
            return
        }
        openAction()
    }

    private func openInitialWallpaperCalendarSettingsIfNeeded() {
        guard openWallpaperCalendarOnAppear,
              didHandleInitialWallpaperCalendarNavigation == false
        else {
            return
        }

        didHandleInitialWallpaperCalendarNavigation = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            openWallpaperCalendarFeatureIfNeeded {
                showWallpaperCalendarSettings = true
            }
        }
    }

#if DEBUG
    private var debugStorefrontSelectionBinding: Binding<String> {
        Binding(
            get: {
                monetization.debugStorefrontCountryCode ?? debugAutomaticStorefront
            },
            set: { newValue in
                let code: String? = (newValue == debugAutomaticStorefront) ? nil : newValue
                monetization.applyDebugStorefrontCountryCode(code)
            }
        )
    }

    private var debugForcePremiumBinding: Binding<Bool> {
        Binding(
            get: { monetization.debugForcePremiumEntitlement },
            set: { monetization.applyDebugForcePremiumEntitlement($0) }
        )
    }
#endif
}

#if DEBUG
private struct DebugWallpaperCalendarAnnouncementOverlayModifier: ViewModifier {
    @Binding var isPresented: Bool
    let openWallpaperCalendarSettings: () -> Void

    func body(content: Content) -> some View {
        content.modifier(WallpaperCalendarAnnouncementOverlayModifier(
            isPresented: $isPresented,
            onDismiss: {
                isPresented = false
            },
            onOpenSettings: {
                isPresented = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    openWallpaperCalendarSettings()
                }
            }
        ))
    }
}
#endif

// メール作成用のラッパーView
struct MailComposerView: UIViewControllerRepresentable {
    let subject: String
    let recipients: [String]?
    let body: String
    
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = context.coordinator
        composer.setSubject(subject)
        composer.setToRecipients(recipients)
        composer.setMessageBody(body, isHTML: false)
        return composer
    }
    
    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let parent: MailComposerView
        
        init(_ parent: MailComposerView) {
            self.parent = parent
        }
        
        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
            controller.dismiss(animated: true)
        }
    }
}

private struct NotificationSettingsSheet: View {
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            NotificationSettingsView()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("閉じる") {
                            isPresented = false
                        }
                    }
                }
        }
    }
}
