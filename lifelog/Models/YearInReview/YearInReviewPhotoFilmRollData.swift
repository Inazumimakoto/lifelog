import Foundation

nonisolated struct YearInReviewPhotoFilmRollData: Equatable, Sendable {
    let totalMediaCount: Int
    let totalPhotoCount: Int
    let totalVideoCount: Int
    let months: [YearInReviewPhotoMonthTile]
}

nonisolated struct YearInReviewPhotoMonthTile: Equatable, Sendable, Identifiable {
    let month: Int
    let representativeMediaPath: String?
    let isVideo: Bool
    let mediaCount: Int
    let fallbackMood: MoodLevel?
    let sampleDate: Date?

    var id: Int { month }
}
