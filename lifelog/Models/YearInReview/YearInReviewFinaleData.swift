import Foundation

nonisolated struct YearInReviewLetterPromptData: Equatable, Sendable {
    let year: Int
    let nextYear: Int
    let letterDeliveryDate: Date
    let lettersWrittenCount: Int
    let lettersOpenedCount: Int
    let sharedLettersReceivedCount: Int
    let anniversariesCelebrated: [YearInReviewAnniversaryHighlight]
}

nonisolated struct YearInReviewClosingData: Equatable, Sendable {
    let year: Int
    let nextYear: Int
    let activeDaysCount: Int
}

nonisolated struct YearInReviewAnniversaryHighlight: Equatable, Sendable, Identifiable {
    let id: UUID
    let title: String
    let date: Date
    let yearsElapsed: Int?
}
