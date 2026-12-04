import Foundation

nonisolated struct YearInReviewYearsInput: Sendable, Equatable {
    var referenceDate: Date
    var calendar: Calendar
    var localEvents: [CalendarEvent] = []
    var calendarExceptions: [CalendarEventException] = []
    var externalEvents: [CalendarEvent] = []
    var tasks: [Task] = []
    var habits: [Habit] = []
    var habitRecords: [HabitRecord] = []
    var diaryEntries: [DiaryEntry] = []
    var healthSummaries: [HealthSummary] = []
    var letters: [Letter] = []
    var sharedLetters: [SharedLetter] = []
    var anniversaries: [Anniversary] = []
}
