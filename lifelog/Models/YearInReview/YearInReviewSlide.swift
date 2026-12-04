import Foundation

nonisolated enum YearInReviewSlide: Equatable, Sendable, Identifiable {
    case cover(YearInReviewCoverData)
    case scheduleAndTasks(YearInReviewScheduleData)
    case busiestWeek(YearInReviewBusiestWeek)
    case habits(YearInReviewHabitData)
    case diaryAndEmotions(YearInReviewDiaryData)
    case moodWave(YearInReviewMoodData)
    case photoFilmRoll(YearInReviewPhotoFilmRollData)
    case footprintMap(YearInReviewFootprintData)
    case homePlaces(YearInReviewHomePlacesData)
    case stepsHighlight(YearInReviewStepsData)
    case mostWalkedDay(YearInReviewMostWalkedDay)
    case sleepAndFitness(YearInReviewSleepFitnessData)
    case personality(YearInReviewPersonality)
    case shareCard(YearInReviewShareSummary)
    case letterPrompt(YearInReviewLetterPromptData)
    case closing(YearInReviewClosingData)

    nonisolated enum ID: String, Sendable {
        case cover, scheduleAndTasks, busiestWeek, habits, diaryAndEmotions, moodWave, photoFilmRoll
        case footprintMap, homePlaces, stepsHighlight, mostWalkedDay, sleepAndFitness, personality
        case shareCard, letterPrompt, closing
    }

    var id: ID {
        switch self {
        case .cover: return .cover
        case .scheduleAndTasks: return .scheduleAndTasks
        case .busiestWeek: return .busiestWeek
        case .habits: return .habits
        case .diaryAndEmotions: return .diaryAndEmotions
        case .moodWave: return .moodWave
        case .photoFilmRoll: return .photoFilmRoll
        case .footprintMap: return .footprintMap
        case .homePlaces: return .homePlaces
        case .stepsHighlight: return .stepsHighlight
        case .mostWalkedDay: return .mostWalkedDay
        case .sleepAndFitness: return .sleepAndFitness
        case .personality: return .personality
        case .shareCard: return .shareCard
        case .letterPrompt: return .letterPrompt
        case .closing: return .closing
        }
    }
}

nonisolated struct YearInReviewCoverData: Equatable, Sendable {
    let year: Int
    let activeDaysCount: Int
    let periodStart: Date
    let periodEnd: Date
    let isYearInProgress: Bool
    let highlights: [YearInReviewCoverHighlight]
}

nonisolated enum YearInReviewCoverHighlight: Equatable, Sendable, Identifiable {
    case events(Int)
    case tasks(Int)
    case habits(Int)
    case diaryDays(Int)
    case photos(Int)
    case spots(Int)
    case steps(Int)

    var id: String {
        switch self {
        case .events: return "events"
        case .tasks: return "tasks"
        case .habits: return "habits"
        case .diaryDays: return "diaryDays"
        case .photos: return "photos"
        case .spots: return "spots"
        case .steps: return "steps"
        }
    }

    var count: Int {
        switch self {
        case .events(let count), .tasks(let count), .habits(let count), .diaryDays(let count),
             .photos(let count), .spots(let count), .steps(let count):
            return count
        }
    }
}
