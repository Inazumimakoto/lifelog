import Foundation

/// A value snapshot. Localized names are resolved by the caller before background aggregation.
nonisolated struct YearInReviewInput: Sendable, Equatable {
    var year: Int
    var referenceDate: Date
    var calendar: Calendar
    var locale: Locale
    var weekStart: CalendarWeekStart = .sunday
    var isDiaryTextHidden = false
    var localEvents: [CalendarEvent] = []
    var calendarExceptions: [CalendarEventException] = []
    var externalEvents: [CalendarEvent] = []
    var tasks: [Task] = []
    var habits: [Habit] = []
    var habitRecords: [HabitRecord] = []
    var diaryEntries: [DiaryEntry] = []
    var emotionTags: [EmotionTag] = []
    var locationVisitTagDefinitions: [LocationVisitTagDefinition] = []
    var healthSummaries: [HealthSummary] = []
    var letters: [Letter] = []
    var sharedLetters: [SharedLetter] = []
    var anniversaries: [Anniversary] = []
    var localizedEmotionTagNames: [UUID: String] = [:]
}
