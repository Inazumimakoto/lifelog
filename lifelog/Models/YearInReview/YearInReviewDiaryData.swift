import Foundation

nonisolated struct YearInReviewDiaryData: Equatable, Sendable {
    let entriesCount: Int
    let uniqueDaysWritten: Int
    let longestWritingStreak: Int
    let totalCharacters: Int
    var manuscriptPages: Double { Double(totalCharacters) / 400 }
    var paperbackPages: Double { Double(totalCharacters) / 600 }
    var paperbackBooks: Double { Double(totalCharacters) / 100_000 }
    let longestEntryDay: YearInReviewLongestDiaryDay?
    let topEmotionTags: [YearInReviewEmotionTagCount]
}

nonisolated struct YearInReviewLongestDiaryDay: Equatable, Sendable {
    let date: Date
    let characterCount: Int
}

nonisolated struct YearInReviewEmotionTagCount: Equatable, Sendable, Identifiable {
    let id: UUID
    let emoji: String
    let name: String
    let localizedName: String
    let count: Int
}
