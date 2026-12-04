import Foundation

nonisolated struct YearInReviewPersonality: Equatable, Sendable {
    let kind: YearInReviewPersonalityKind
    let symbolName: String
    let evidence: [YearInReviewPersonalityEvidence]
}

nonisolated enum YearInReviewPersonalityKind: String, Equatable, Sendable, CaseIterable, Identifiable {
    case explorer, habitMaster, taskCrusher, storyteller, nightCreator
    case morningSprinter, socialConnector, balancedAllRounder

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .explorer: return "map.fill"
        case .habitMaster: return "checkmark.seal.fill"
        case .taskCrusher: return "checklist"
        case .storyteller: return "book.fill"
        case .nightCreator: return "moon.fill"
        case .morningSprinter: return "sunrise.fill"
        case .socialConnector: return "person.2.fill"
        case .balancedAllRounder: return "circle.hexagongrid.fill"
        }
    }
}

nonisolated enum YearInReviewPersonalityEvidence: Equatable, Sendable {
    case eventsCompleted(Int)
    case tasksCompleted(Int)
    case habitStreak(Int)
    case diaryDays(Int)
    case uniqueSpots(Int)
    case totalSteps(Int)
    case earlyWake(minutes: Int)
    case lateBedtime(minutes: Int)
    case visitTagTop(name: String, count: Int)
    case perfectHabitDays(Int)
}
