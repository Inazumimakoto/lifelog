//
//  Utilities.swift
//  lifelog
//
//  Created by Codex on 2025/11/14.
//

import Foundation
import Combine
import SwiftUI
import WidgetKit

// Color(hex:) は共有ファイル ColorHex.swift へ移動した。

private enum AppLocaleProvider {
    static let locale = Locale.autoupdatingCurrent
}

extension DateFormatter {
    static let localizedMonthDayWeekday: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.setLocalizedDateFormatFromTemplate("MdEEE")
        formatter.timeZone = .autoupdatingCurrent
        return formatter
    }()

    static let localizedYear: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.setLocalizedDateFormatFromTemplate("y")
        formatter.timeZone = .autoupdatingCurrent
        return formatter
    }()

    static let numericYear: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = .autoupdatingCurrent
        formatter.timeZone = .autoupdatingCurrent
        formatter.dateFormat = "yyyy"
        return formatter
    }()

    private static let dateOnlyStyles: [Style: DateFormatter] = {
        var result: [Style: DateFormatter] = [:]
        for style in [Style.none, .short, .medium, .long, .full] {
            let formatter = DateFormatter()
            formatter.locale = .autoupdatingCurrent
            formatter.timeZone = .autoupdatingCurrent
            formatter.dateStyle = style
            formatter.timeStyle = .none
            result[style] = formatter
        }
        return result
    }()

    static func dateOnly(style: Style) -> DateFormatter {
        dateOnlyStyles[style] ?? dateOnlyStyles[.medium]!
    }

    static let japaneseMonthDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.setLocalizedDateFormatFromTemplate("Md")
        return formatter
    }()

    static let japaneseYearMonthDay: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.setLocalizedDateFormatFromTemplate("yMd")
        return formatter
    }()

    static let japaneseWeekdayWide: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.dateFormat = "EEEE"
        return formatter
    }()

    static let japaneseWeekdayNarrow: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.dateFormat = "EEEEE"
        return formatter
    }()

    static let japaneseTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter
    }()

    static let memoPadDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.setLocalizedDateFormatFromTemplate("MdHm")
        return formatter
    }()

    static let compactDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = AppLocaleProvider.locale
        formatter.setLocalizedDateFormatFromTemplate("yMd")
        return formatter
    }()
}

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    func isSameDay(as other: Date) -> Bool {
        Calendar.current.isDate(self, inSameDayAs: other)
    }

    func formatted(_ style: DateFormatter.Style = .medium) -> String {
        DateFormatter.dateOnly(style: style).string(from: self)
    }

    func formattedTime() -> String {
        DateFormatter.japaneseTime.string(from: self)
    }

    var jaMonthDayString: String {
        DateFormatter.japaneseMonthDay.string(from: self)
    }

    var jaYearMonthDayString: String {
        DateFormatter.japaneseYearMonthDay.string(from: self)
    }

    var jaWeekdayWideString: String {
        DateFormatter.japaneseWeekdayWide.string(from: self)
    }

    var jaWeekdayNarrowString: String {
        DateFormatter.japaneseWeekdayNarrow.string(from: self)
    }

    var jaWeekdayString: String {
        jaWeekdayNarrowString
    }

    /// 12月5日(火) 形式
    var jaMonthDayWeekdayString: String {
        DateFormatter.localizedMonthDayWeekday.string(from: self)
    }

    /// 2024年 形式
    var jaYearString: String {
        DateFormatter.localizedYear.string(from: self)
    }

    func memoPadDisplayString(relativeTo reference: Date = Date()) -> String {
        if Calendar.current.isDate(self, inSameDayAs: reference) {
            return DateFormatter.japaneseTime.string(from: self)
        }
        return DateFormatter.memoPadDateTime.string(from: self)
    }

    /// YYYY/MM/DD(曜日) 形式
    var compactDateString: String {
        let dateStr = DateFormatter.compactDate.string(from: self)
        let weekday = DateFormatter.japaneseWeekdayNarrow.string(from: self)
        return "\(dateStr)(\(weekday))"
    }

    /// 12/07(日) 形式
    var slashMonthDayWeekdayString: String {
        let dateStr = DateFormatter.japaneseMonthDay.string(from: self)
        let weekday = DateFormatter.japaneseWeekdayNarrow.string(from: self)
        return "\(dateStr)(\(weekday))"
    }

    /// 年のみ: 2024
    var yearString: String {
        DateFormatter.numericYear.string(from: self)
    }

    /// Date heading with an abbreviated weekday, preserving Japan's compact style.
    var monthDayWeekdayString: String {
        if AppLocaleProvider.locale.language.languageCode == .japanese {
            return slashMonthDayWeekdayString
        }
        return formatted(.dateTime.month(.abbreviated).day().weekday(.abbreviated))
    }
}

extension Date: Identifiable {
    public var id: TimeInterval { timeIntervalSince1970 }
}

enum ReminderDisplay {
    static func eventReminderDate(for event: CalendarEvent) -> Date? {
        if let minutes = event.reminderMinutes, minutes > 0 {
            return event.startDate.addingTimeInterval(-Double(minutes * 60))
        }

        if let reminderDate = event.reminderDate {
            return reminderDate
        }

        guard NotificationSettingsManager.shared.isEventCategoryNotificationEnabled else {
            return nil
        }

        let setting = NotificationSettingsManager.shared.getSetting(for: event.calendarName)
            ?? CategoryNotificationSetting(categoryName: event.calendarName)
        guard setting.enabled else { return nil }

        if setting.useRelativeTime {
            return event.startDate.addingTimeInterval(-Double(setting.minutesBefore * 60))
        }

        var calendar = Calendar.current
        if event.isAllDay, let identifier = event.dateOnlyTimeZoneIdentifier, let zone = TimeZone(identifier: identifier) {
            calendar.timeZone = zone
        }
        return calendar.date(
            bySettingHour: setting.hour,
            minute: setting.minute,
            second: 0,
            of: event.startDate
        ) ?? event.startDate
    }

    static func eventReminderLabel(for event: CalendarEvent) -> String? {
        guard let reminderDate = eventReminderDate(for: event) else { return nil }
        return reminderTimeLabel(for: reminderDate, referenceDate: event.startDate)
    }

    static func taskReminderLabel(for task: Task) -> String? {
        guard let reminderDate = task.reminderDate else { return nil }
        let referenceDate = TaskPresentation.displayDate(for: task, preferring: .start) ?? reminderDate
        return reminderTimeLabel(for: reminderDate, referenceDate: referenceDate)
    }

    private static func reminderTimeLabel(for reminderDate: Date, referenceDate: Date) -> String {
        if Calendar.current.isDate(reminderDate, inSameDayAs: referenceDate) {
            return reminderDate.formattedTime()
        }
        return DateFormatter.memoPadDateTime.string(from: reminderDate)
    }
}

extension Collection where Element == HabitRecord {
    func record(for habit: Habit, on date: Date) -> HabitRecord? {
        first { $0.habitID == habit.id && Calendar.current.isDate($0.date, inSameDayAs: date) }
    }
}

extension Color {
    static func from(cgColor: CGColor?) -> Color? {
        guard let cgColor else { return nil }
        return Color(cgColor)
    }
}

extension CGColor {
    var hexString: String? {
        guard let comps = converted(to: CGColorSpaceCreateDeviceRGB(), intent: .defaultIntent, options: nil)?.components,
              comps.count >= 3 else { return nil }
        let r = Int(round(comps[0] * 255))
        let g = Int(round(comps[1] * 255))
        let b = Int(round(comps[2] * 255))
        return String(format: "#%02X%02X%02X", r, g, b)
    }
}


@MainActor
enum CategoryPalette {
    struct CustomCategory: Codable, Hashable, Identifiable {
        var name: String
        var colorName: String

        var id: String { name }
    }

    private static let storageKey = "CategoryPalette_Categories_V3"
    private static let defaults = UserDefaults.standard
    private static let sharedDefaults = UserDefaults(suiteName: PersistenceController.appGroupIdentifier)
    private static var cachedCategoriesData: Data?
    private static var cachedCategories: [String: String]?
    private static let changesSubject = PassthroughSubject<Void, Never>()
    private static let categoryReplacementsSubject = PassthroughSubject<(oldName: String, newName: String), Never>()

    /// Category colors are presentation inputs even when event/category names do
    /// not change. Publish after storage updates so observers read the new color.
    static var changes: AnyPublisher<Void, Never> {
        changesSubject.eraseToAnyPublisher()
    }

    static var categoryReplacements: AnyPublisher<(oldName: String, newName: String), Never> {
        categoryReplacementsSubject.eraseToAnyPublisher()
    }

    static func notifyCategoryReplacement(from oldName: String, to newName: String) {
        guard oldName != newName else { return }
        categoryReplacementsSubject.send((oldName: oldName, newName: newName))
    }

    private static let defaultCategories: [String: String] = [
        "仕事": "orange", "趣味": "green", "旅行": "blue"
    ]

    static let colorChoices: [String] = AppColorPalette.presets

    static func initializeIfNeeded() {
        // Seed a new installation once. Deleted or renamed built-in categories
        // are user choices and must not be restored on the next launch.
        if let data = sharedDefaults?.data(forKey: storageKey),
           decodedCategories(from: data) != nil {
            return
        }
        if let data = defaults.data(forKey: storageKey),
           decodedCategories(from: data) != nil {
            sharedDefaults?.set(data, forKey: storageKey)
            return
        }
        persist(map: defaultCategories, force: true)
    }

    static func color(for name: String) -> Color {
        let key = normalized(name)
        if let token = allCategoriesMapping()[key] {
            return AppColorPalette.color(for: token)
        }
        return .accentColor
    }

    static func allCategories() -> [CustomCategory] {
        allCategoriesMapping()
            .map { CustomCategory(name: $0.key, colorName: $0.value) }
            .sorted(by: { $0.name < $1.name })
    }
    
    static func allCategoryNames() -> [String] {
        allCategories().map { $0.name }
    }

    static func displayName(for name: String) -> String {
        BuiltInDisplayName.category(name)
    }

    static func saveCategory(name: String, colorName: String) {
        var map = allCategoriesMapping()
        map[name] = colorName
        persist(map: map)
    }

    static func deleteCategory(_ name: String) {
        var map = allCategoriesMapping()
        map.removeValue(forKey: name)
        persist(map: map)
    }

    static func renameCategory(oldName: String, newName: String, colorName: String) {
        var map = allCategoriesMapping()
        if oldName != newName {
            map.removeValue(forKey: oldName)
        }
        map[newName] = colorName
        persist(map: map)
    }

    private static func allCategoriesMapping() -> [String: String] {
        // Calendar rows repeatedly request colors while scrolling. Decode once
        // per stored payload; checking the payload also sees widget/other-process
        // changes and avoids keeping stale category colors.
        if let data = sharedDefaults?.data(forKey: storageKey),
           let decoded = decodedCategories(from: data) {
            return decoded
        }

        if let data = defaults.data(forKey: storageKey),
           let decoded = decodedCategories(from: data) {
            sharedDefaults?.set(data, forKey: storageKey)
            return decoded
        }

        return defaultCategories
    }

    private static func decodedCategories(from data: Data) -> [String: String]? {
        if data == cachedCategoriesData, let cachedCategories { return cachedCategories }
        guard let decoded = try? JSONDecoder().decode([String: String].self, from: data) else { return nil }
        cachedCategoriesData = data
        cachedCategories = decoded
        return decoded
    }

    private static func persist(map: [String: String], force: Bool = false) {
        guard force || map != allCategoriesMapping() else { return }
        if let data = try? JSONEncoder().encode(map) {
            cachedCategoriesData = data
            cachedCategories = map
            defaults.set(data, forKey: storageKey)
            sharedDefaults?.set(data, forKey: storageKey)
            WidgetCenter.shared.reloadTimelines(ofKind: "ScheduleWidget")
            changesSubject.send()
        }
    }

    private static func normalized(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static var defaultCategoryName: String {
        let categories = allCategoriesMapping()
        if categories["仕事"] != nil {
            return "仕事"
        }
        return categories.keys.sorted().first ?? "仕事"
    }

}

/// Child views can keep their event inputs unchanged while independently
/// observing category colors. This does not rebuild calendar data or view state.
@MainActor
final class CategoryPaletteObserver: ObservableObject {
    static let shared = CategoryPaletteObserver()
    let objectWillChange = ObservableObjectPublisher()

    private var observation: AnyCancellable?

    private init() {
        observation = CategoryPalette.changes
            .sink { [weak self] in self?.objectWillChange.send() }
    }
}

enum BuiltInDisplayName {
    static func category(_ key: String) -> String {
        switch key {
        case "仕事": return String(localized: "仕事")
        case "趣味": return String(localized: "趣味")
        case "旅行": return String(localized: "旅行")
        case "プライベート": return String(localized: "プライベート")
        case "健康": return String(localized: "健康")
        case "学習": return String(localized: "学習")
        case "習慣": return String(localized: "習慣")
        case "タイムカプセル": return String(localized: "タイムカプセル")
        default: return key
        }
    }

    static func locationVisitTag(_ key: String) -> String {
        switch key {
        case "ご飯": return String(localized: "ご飯")
        case "カフェ": return String(localized: "カフェ")
        case "仕事": return String(localized: "仕事")
        case "勉強": return String(localized: "勉強")
        case "買い物": return String(localized: "買い物")
        case "旅行": return String(localized: "旅行")
        case "観光": return String(localized: "観光")
        case "運動": return String(localized: "運動")
        case "用事": return String(localized: "用事")
        case "友人": return String(localized: "友人")
        case "家族": return String(localized: "家族")
        case "デート": return String(localized: "デート")
        default: return key
        }
    }

    static func emotionTag(_ key: String) -> String {
        switch key {
        case "悲しい": return String(localized: "悲しい")
        case "イライラ": return String(localized: "イライラ")
        case "不安": return String(localized: "不安")
        case "疲れた": return String(localized: "疲れた")
        case "落ち込み": return String(localized: "落ち込み")
        case "普通": return String(localized: "普通")
        case "モヤモヤ": return String(localized: "モヤモヤ")
        case "まあまあ": return String(localized: "まあまあ")
        case "楽しい": return String(localized: "楽しい")
        case "嬉しい": return String(localized: "嬉しい")
        case "穏やか": return String(localized: "穏やか")
        case "やる気": return String(localized: "やる気")
        case "充実": return String(localized: "充実")
        default: return key
        }
    }
}
