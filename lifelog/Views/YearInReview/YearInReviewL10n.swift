import Foundation

/// Display copy for the annual review (§4.15). User content is passed through verbatim.
enum YearInReviewL10n: String, CaseIterable {
    case title, bannerSubtitle, bannerFootnote, hideBanner, resetBanner
    case authenticate, close, previous, next, loading
    case chooseYear, schedule, events, scheduledHours
    case tasks, highPriority, onTime, categories, busyWeek
    case habits, mvp, checkIns, perfectDays, strongestWeekday
    case habitRate, grass, diary, diaryDays, characters
    case longestEntry, emotionTags, moodStory, mood, condition
    case brightest, filmRoll, photos, videos, footprints
    case spots, visits, farthest, pause, resume
    case replay, homePlaces, visitTags, steps, dailySteps
    case distance, mostWalked, sleepFitness, averageSleep, bedtime
    case wakeTime, earlyBird, balanced, nightOwl, bestSleep
    case deepSleep, latestNight, rings, energy, exercise
    case lifeType, explorer, explorerDetail, habitMaster, habitMasterDetail
    case taskCrusher, taskCrusherDetail, storyteller, storytellerDetail, nightCreator
    case nightCreatorDetail, morningSprinter, morningSprinterDetail, socialConnector, socialConnectorDetail
    case balancedAllRounder, balancedAllRounderDetail, writtenLetters, openedLetters, receivedLetters
    case anniversaries, makeCard, restart, share, privacy
    case savePhoto, photoSaved, photoDenied, photoRestricted, photoFailed
    case includePlace, includePhoto, choosePhoto, includeTags, averageMood, averageCondition, monthAxis

    case media, recordedDays, allTypes, typeCatalog, shareCardTitle, editShareCard, futureLetter
    case itemCount, checkInCount, dayCount, mediaCount, placeCount, stepCount
    case coverSubgreeting

    /// The main bundle's language follows iOS and is chosen at launch. A locale change
    /// also invalidates previously formatted numbers and measurements within this process.
    enum DisplayValue: Hashable {
        case integer(Int), decimal(Double), minutes(Int64), distance(Double), energy(Double)
        case template(String, [String])
    }

    private final class Strings: NSObject {
        var templates: [String: String] = [:]
        var formatted: [DisplayValue: String] = [:]

        override init() {
            super.init()
            NotificationCenter.default.addObserver(self, selector: #selector(localeChanged),
                                                   name: NSLocale.currentLocaleDidChangeNotification, object: nil)
        }

        @objc nonisolated private func localeChanged() {
            _Concurrency.Task { @MainActor in
                self.templates.removeAll()
                self.formatted.removeAll()
            }
        }
    }

    private static let strings = Strings()

    private static func template(_ key: String) -> String {
        if let text = strings.templates[key] { return text }
        let text = Bundle.main.localizedString(forKey: key, value: nil, table: "YearInReview")
        strings.templates[key] = text
        return text
    }

    static func formatted(_ value: DisplayValue, using format: () -> String) -> String {
        if let text = strings.formatted[value] { return text }
        if strings.formatted.count >= 256 { strings.formatted.removeAll(keepingCapacity: true) }
        let text = format()
        strings.formatted[value] = text
        return text
    }

    static func number(_ value: Int) -> String { formatted(.integer(value)) { value.formatted() } }

    var text: String { Self.template(rawValue) }

    private static func format(_ key: String, _ values: String...) -> String {
        formatted(.template(key, values)) {
            String(format: template(key), locale: Locale.current, arguments: values)
        }
    }

    static func coverGreeting(_ year: Int) -> String {
        format("coverGreeting", String(year))
    }

    static func coverCount(_ highlight: YearInReviewCoverHighlight, count: Int) -> String {
        let key: Self = switch highlight {
        case .events, .tasks: .itemCount
        case .habits: .checkInCount
        case .diaryDays: .dayCount
        case .photos: .mediaCount
        case .spots: .placeCount
        case .steps: .stepCount
        }
        return format(key.rawValue, number(count))
    }

    static func activeDaysStacked(_ count: Int) -> String {
        format("activeDaysStacked", number(count))
    }

    static func catalogBadge(_ year: Int) -> String {
        format("catalogBadge", String(year))
    }

    static func catalogTeaser(_ nextYear: Int) -> String {
        format("catalogTeaser", String(nextYear))
    }

    static func letterInvitation(_ nextYear: Int) -> String {
        format("letterInvitation", String(nextYear))
    }

    static func closingWish(_ nextYear: Int) -> String {
        format("closingWish", String(nextYear))
    }

    static func bannerTitle(_ year: Int) -> String {
        format("bannerTitle", String(year))
    }

    static func empty(_ year: Int) -> String {
        format("empty", String(year))
    }

    static func activeDays(_ count: Int) -> String {
        format("activeDays", number(count))
    }

    static func streak(_ count: Int) -> String {
        format("streak", number(count))
    }

    static func manuscript(_ count: Double) -> String {
        format("manuscript", decimal(count))
    }

    static func paperPages(_ count: Double) -> String {
        format("paperPages", decimal(count))
    }

    static func paperBooks(_ count: Double) -> String {
        format("paperBooks", decimal(count))
    }

    static func yamanote(_ count: Double) -> String {
        format("yamanote", decimal(count))
    }

    static func tokyoOsaka(_ count: Double) -> String {
        format("tokyoOsaka", decimal(count))
    }

    static func japanLength(_ percent: Double) -> String {
        format("japanLength", percentage(percent / 100))
    }

    static func marathons(_ count: Double) -> String {
        format("marathons", decimal(count))
    }

    static func earth(_ percent: Double, marathons: Double) -> String {
        format("earth", percentage(percent / 100), decimal(marathons))
    }

    static func closing(_ year: Int) -> String {
        format("closing", String(year))
    }

    static func writeLetter(_ year: Int) -> String {
        format("writeLetter", String(year))
    }

    static func eventEvidence(_ count: Int) -> String {
        format("eventEvidence", number(count))
    }

    static func taskEvidence(_ count: Int) -> String {
        format("taskEvidence", number(count))
    }

    static func diaryEvidence(_ count: Int) -> String {
        format("diaryEvidence", number(count))
    }

    static func spotEvidence(_ count: Int) -> String {
        format("spotEvidence", number(count))
    }

    static func stepEvidence(_ count: Int) -> String {
        format("stepEvidence", number(count))
    }

    static func wakeEvidence(_ time: String) -> String {
        format("wakeEvidence", time)
    }

    static func bedEvidence(_ time: String) -> String {
        format("bedEvidence", time)
    }

    static func tagEvidence(_ name: String, count: Int) -> String {
        tagEvidence(displayName: BuiltInDisplayName.locationVisitTag(name), count: count)
    }

    static func tagEvidence(displayName: String, count: Int) -> String {
        format("tagEvidence", displayName, number(count))
    }

    static func perfectEvidence(_ count: Int) -> String {
        format("perfectEvidence", number(count))
    }
}
