import Foundation

nonisolated struct YearInReviewShareSummary: Equatable, Sendable {
    let year: Int
    let personality: YearInReviewPersonality
    let activeDaysCount: Int
    let totalEvents: Int
    let completedTasksCount: Int
    let totalSteps: Int?
    let distanceComparison: YearInReviewDistanceComparison?
    let diaryDaysCount: Int
    let habitCompletionsCount: Int
    let uniqueSpotsCount: Int
    /// One level per calendar month, ordered January through December.
    let miniGrassLevels: [Int]
    let topPlaceName: String?
    let representativePhotoPath: String?
    let representativePhotoIsVideo: Bool
    let topEmotionTags: [YearInReviewEmotionTagCount]
    let photoCandidates: [YearInReviewSharePhotoCandidate]

    /// Use the returned value when rendering or exporting the share card.
    func applying(_ options: YearInReviewShareOptions) -> Self {
        let photo: (path: String?, isVideo: Bool)
        if !options.includeRepresentativePhoto {
            photo = (nil, false)
        } else if let chosen = options.selectedPhotoPath, photoCandidates.contains(where: { $0.path == chosen }) {
            photo = (chosen, false)
        } else if representativePhotoPath == nil || representativePhotoIsVideo, let first = photoCandidates.first {
            photo = (first.path, false)
        } else {
            photo = (representativePhotoPath, representativePhotoPath != nil && representativePhotoIsVideo)
        }
        return Self(
            year: year, personality: personality, activeDaysCount: activeDaysCount,
            totalEvents: totalEvents, completedTasksCount: completedTasksCount,
            totalSteps: totalSteps, distanceComparison: distanceComparison, diaryDaysCount: diaryDaysCount,
            habitCompletionsCount: habitCompletionsCount, uniqueSpotsCount: uniqueSpotsCount,
            miniGrassLevels: miniGrassLevels,
            topPlaceName: options.includeTopPlaceName ? topPlaceName : nil,
            representativePhotoPath: photo.path, representativePhotoIsVideo: photo.isVideo,
            topEmotionTags: options.includeEmotionTags ? topEmotionTags : [],
            photoCandidates: photoCandidates
        )
    }
}

nonisolated struct YearInReviewSharePhotoCandidate: Equatable, Sendable, Identifiable {
    let path: String
    let date: Date
    let month: Int

    var id: String { path }
}
