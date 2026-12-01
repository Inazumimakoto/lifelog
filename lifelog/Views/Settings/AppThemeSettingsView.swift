import SwiftUI

struct AppThemeSettingsView: View {
    @AppStorage(AppTheme.selectionKey) private var storedSelection: String?
    @AppStorage(AppTheme.legacyBackgroundKey) private var legacyBackground = ""
    @AppStorage(AppIconPalette.followsThemeKey) private var iconFollowsTheme = true
    @Environment(\.deviceColorScheme) private var deviceColorScheme
    @EnvironmentObject private var appIconCoordinator: AppIconCoordinator
    @ObservedObject private var monetization = MonetizationService.shared
    @State private var showPaywall = false
    @State private var isEditingIcon = false

    private var selection: AppTheme.Selection {
        AppTheme.Selection(storedValue: storedSelection, legacyBackground: legacyBackground)
            .effective(canUseCustomTheme: monetization.canUseCustomTheme)
    }

    var body: some View {
        Form {
            if !monetization.canUseCustomTheme {
                Section {
                    PremiumLockCard(
                        title: String(localized: "アプリテーマ・アイコン変更を解放"),
                        message: String(localized: "アプリのテーマやアイコンを変更するには、プレミアムプランが必要です。"),
                        actionTitle: String(localized: "プレミアムプランを見る"),
                        action: { showPaywall = true }
                    )
                }
            }
            iconSection
            Section {
                themeButton("appTheme.system", choice: .system) {
                    Image(systemName: "circle.lefthalf.filled")
                        .font(.title2)
                }
                ForEach(AppTheme.Preset.allCases) { preset in
                    themeButton(preset.localizedName, choice: preset.selection) {
                        Circle()
                            .fill(AppTheme.color(hex: preset.selection.backgroundHex))
                            .overlay(Circle().strokeBorder(.primary.opacity(0.25)))
                            .overlay(alignment: .bottomTrailing) {
                                Circle()
                                    .fill(AppTheme.color(hex: preset.selection.accentHex))
                                    .frame(width: 14, height: 14)
                            }
                    }
                }
            }
            Section {
                ColorPicker("背景色", selection: backgroundColor, supportsOpacity: false)
                    .disabled(!monetization.canUseCustomTheme)
                ColorPicker("appTheme.accentColor", selection: accentColor, supportsOpacity: false)
                    .disabled(!monetization.canUseCustomTheme)
            } header: {
                Text("appTheme.custom")
            } footer: {
                Text("appTheme.colorDescription")
            }
        }
        .appThemeBackground()
        .navigationTitle("appTheme.title")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { updateIconEditing(monetization.canUseCustomTheme) }
        .onChange(of: monetization.canUseCustomTheme) { _, canUseCustomTheme in
            updateIconEditing(canUseCustomTheme)
        }
        .onDisappear { updateIconEditing(false) }
        .sheet(isPresented: $showPaywall) {
            PremiumPaywallView()
        }
    }

    private func updateIconEditing(_ editing: Bool) {
        guard editing != isEditingIcon else { return }
        isEditingIcon = editing
        if editing {
            appIconCoordinator.beginEditing()
        } else {
            appIconCoordinator.endEditing()
        }
    }

    private var iconSection: some View {
        let followsTheme = Binding(
            get: { monetization.canUseCustomTheme && iconFollowsTheme },
            set: { if monetization.canUseCustomTheme { iconFollowsTheme = $0 } }
        )
        let palette = AppIconPalette.resolve(
            selection: selection,
            followsTheme: followsTheme.wrappedValue,
            systemColorScheme: deviceColorScheme
        )
        return Section {
            Toggle(isOn: followsTheme) {
                HStack(spacing: 12) {
                    AppIconPreview(palette: palette)
                        .frame(width: 48, height: 48)
                        .accessibilityHidden(true)
                    Text("appTheme.iconFollowsTheme")
                }
            }
            .disabled(!monetization.canUseCustomTheme)
            if let failure = appIconCoordinator.failure {
                switch failure {
                case .unsupported:
                    Text("appTheme.iconUnavailable")
                        .font(.footnote)
                case .changeFailed:
                    Text("appTheme.iconError")
                        .font(.footnote)
                    Button("appTheme.retryIcon") { appIconCoordinator.retry() }
                }
            }
        } header: {
            Text("appTheme.homeScreenIcon")
        } footer: {
            Text("appTheme.iconDescription")
        }
    }

    private var backgroundColor: Binding<Color> {
        Binding {
            AppTheme.color(hex: selection.backgroundHex)
        } set: { color in
            if monetization.canUseCustomTheme, let hex = AppTheme.hex(from: color) {
                storedSelection = AppTheme.Selection(backgroundHex: hex, accentHex: selection.accentHex).storedValue
            }
        }
    }

    private var accentColor: Binding<Color> {
        Binding {
            Color(hex: selection.accentHex) ?? .accentColor
        } set: { color in
            if monetization.canUseCustomTheme, let hex = AppTheme.hex(from: color) {
                storedSelection = AppTheme.Selection(backgroundHex: selection.backgroundHex, accentHex: hex).storedValue
            }
        }
    }

    private func themeButton(
        _ title: LocalizedStringKey,
        choice: AppTheme.Selection,
        @ViewBuilder swatch: () -> some View
    ) -> some View {
        let selected = selection == choice
        let locked = choice != .system && !monetization.canUseCustomTheme
        return Button {
            if locked {
                showPaywall = true
            } else if monetization.canUseCustomTheme {
                storedSelection = choice.storedValue
            }
        } label: {
            HStack(spacing: 12) {
                swatch()
                    .frame(width: 26, height: 26)
                    .accessibilityHidden(true)
                Text(title)
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .accessibilityHidden(true)
                } else if locked {
                    Image(systemName: "lock")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel(Text("プレミアム機能"))
                }
            }
            .contentShape(Rectangle())
        }
        .foregroundStyle(.primary)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private extension AppTheme.Preset {
    var localizedName: LocalizedStringKey {
        switch self {
        case .whiteBlue: "appTheme.whiteBlue"
        case .blackBlue: "appTheme.blackBlue"
        case .mint: "appTheme.mint"
        case .sky: "appTheme.sky"
        case .lavender: "appTheme.lavender"
        case .rose: "appTheme.rose"
        case .forest: "appTheme.forest"
        case .midnight: "appTheme.midnight"
        }
    }
}
