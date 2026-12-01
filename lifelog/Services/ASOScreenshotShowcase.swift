import Foundation
import SwiftData
import SwiftUI
import UIKit
import WidgetKit
import os

#if DEBUG && targetEnvironment(simulator)
enum ASOScreenshotScreen: String {
    case reviewCalendar = "review-calendar"
    case today = "today"
    case scheduleMonth = "schedule-month"
    case reviewMap = "review-map"
    case habits = "habits"
    case countdown = "countdown"
    case health = "health"
    case diaryDetail = "diary-detail"
    case letters = "letters"
    case wallpaperLockscreen = "wallpaper-lockscreen"
    case shopping = "shopping"
    case widgetGallery = "widget-gallery"
}

enum ASOShowcaseLang {
    case ja, en, ko, zhHans, zhHant, de, fr, es, ptBR, th, it, vi, id

    static var current: ASOShowcaseLang {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "-aso-lang"), args.indices.contains(idx + 1) {
            return parse(args[idx + 1])
        }
        return parse(Locale.preferredLanguages.first ?? "ja")
    }

    private static func parse(_ raw: String) -> ASOShowcaseLang {
        let subtags = raw.lowercased().split(whereSeparator: { $0 == "-" || $0 == "_" })
        switch subtags.first {
        case "en": return .en
        case "ko": return .ko
        case "tw", "hk": return .zhHant
        case "zh":
            return subtags.contains("hant") || subtags.contains("tw") || subtags.contains("hk") ? .zhHant : .zhHans
        case "de": return .de
        case "fr": return .fr
        case "es": return .es
        case "pt": return .ptBR
        case "th": return .th
        case "it": return .it
        case "vi": return .vi
        case "id": return .id
        default: return .ja
        }
    }

    var localeIdentifier: String {
        switch self {
        case .ja: return "ja_JP"
        case .en: return "en_US"
        case .ko: return "ko_KR"
        case .zhHans: return "zh_Hans_CN"
        case .zhHant: return "zh_Hant_TW"
        case .de: return "de_DE"
        case .fr: return "fr_FR"
        case .es: return "es_ES"
        case .ptBR: return "pt_BR"
        case .th: return "th_TH"
        case .it: return "it_IT"
        case .vi: return "vi_VN"
        case .id: return "id_ID"
        }
    }

    var weekdaySymbols: [String] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: localeIdentifier)
        return calendar.veryShortStandaloneWeekdaySymbols
    }

    func pick(_ copy: ASOShowcaseCopy) -> String {
        switch self {
        case .ja: return copy.ja
        case .en: return copy.en
        case .ko: return copy.ko
        case .zhHans: return copy.zhHans
        case .zhHant: return copy.zhHant
        case .de: return copy.de
        case .fr: return copy.fr
        case .es: return copy.es
        case .ptBR: return copy.ptBR
        case .th: return copy.th
        case .it: return copy.it
        case .vi: return copy.vi
        case .id: return copy.id
        }
    }
}

enum ASOScreenshotShowcase {
    static var isEnabled: Bool {
        ProcessInfo.processInfo.arguments.contains("-aso-showcase")
    }

    static var requestedScreen: ASOScreenshotScreen? {
        let args = ProcessInfo.processInfo.arguments
        guard let idx = args.firstIndex(of: "-aso-screen"), args.indices.contains(idx + 1) else {
            return nil
        }
        return ASOScreenshotScreen(rawValue: args[idx + 1])
    }

    static var photoSourceDirectory: URL {
        let args = ProcessInfo.processInfo.arguments
        if let idx = args.firstIndex(of: "-aso-photos-dir"), args.indices.contains(idx + 1) {
            return URL(fileURLWithPath: args[idx + 1], isDirectory: true)
        }
        return URL(fileURLWithPath: "/tmp/lifelify_aso/diary_photos", isDirectory: true)
    }
}

extension AppDataStore {
    /// Seeds rich, realistic showcase data in the active language exclusively for simulator ASO screenshot capture.
    func seedASOScreenshotShowcase() {
        guard ASOScreenshotShowcase.isEnabled else { return }
        let L = ASOShowcaseLang.current.pick

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        func day(_ offset: Int) -> Date {
            calendar.date(byAdding: .day, value: offset, to: today)!
        }

        do {
            try modelContext.delete(model: SDTask.self)
            try modelContext.delete(model: SDDiaryEntry.self)
            try modelContext.delete(model: SDHabit.self)
            try modelContext.delete(model: SDHabitRecord.self)
            try modelContext.delete(model: SDAnniversary.self)
            try modelContext.delete(model: SDHealthSummary.self)
            try modelContext.delete(model: SDCalendarEvent.self)
            try modelContext.delete(model: SDCalendarEventException.self)
            try modelContext.delete(model: SDMemoPad.self)
            try modelContext.delete(model: SDLetter.self)
            try modelContext.delete(model: SDShoppingItem.self)
            try modelContext.delete(model: SDShoppingPlace.self)
            try modelContext.save()
        } catch {
            AppLogger.data.error("ASO showcase reset failed: \(error)")
        }

        var importedPhotoPaths: [String] = []
        let sourceDir = ASOScreenshotShowcase.photoSourceDirectory
        for i in 1...27 {
            let fileURL = sourceDir.appendingPathComponent(String(format: "photo_%02d.jpg", i))
            if let data = try? Data(contentsOf: fileURL),
               let saved = try? PhotoStorage.save(data: data) {
                importedPhotoPaths.append(saved)
            }
        }
        func photo(_ index: Int) -> String? {
            guard !importedPhotoPaths.isEmpty else { return nil }
            return importedPhotoPaths[index % importedPhotoPaths.count]
        }

        let catWork = L(.work)
        let catPersonal = L(.personal)
        let catHealth = L(.health)
        let catTravel = L(.travel)
        let catStudy = L(.study)

        let categories = [catWork, catPersonal, catHealth, catTravel, catStudy]
        for oldName in CategoryPalette.allCategoryNames() where !categories.contains(oldName) {
            CategoryPalette.deleteCategory(oldName)
        }
        CategoryPalette.saveCategory(name: catWork, colorName: "#2563EB")
        CategoryPalette.saveCategory(name: catPersonal, colorName: "#10B981")
        CategoryPalette.saveCategory(name: catHealth, colorName: "#F59E0B")
        CategoryPalette.saveCategory(name: catTravel, colorName: "#EC4899")
        CategoryPalette.saveCategory(name: catStudy, colorName: "#8B5CF6")

        let tagCafe = L(.cafe)
        let tagFood = L(.food)
        let tagWalk = L(.fitness)
        let tagSight = L(.sights)
        let tagFriend = L(.friends)
        let tagStudy = L(.studying)
        let tagWork = L(.work)
        let tagTravel = L(.travel)
        let tagShop = L(.shopping)

        let tags = [tagCafe, tagFood, tagWalk, tagSight, tagFriend, tagStudy, tagWork, tagTravel, tagShop]
        locationVisitTagDefinitions = tags.enumerated().map { index, name in
            LocationVisitTagDefinition(name: name, sortOrder: index)
        }
        persistLocationVisitTags()

        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: today))!
        let daysFromMonthStart = calendar.dateComponents([.day], from: monthStart, to: today).day ?? 26

        struct ShowcaseSpot {
            let dayOffsetFromMonthStart: Int
            let name: String
            let address: String
            let lat: Double
            let lon: Double
            let tags: [String]
            let photoIndex: Int
            let note: String
            let mood: MoodLevel
            let condition: Int
        }

        let curatedEntries: [ShowcaseSpot] = [
            ShowcaseSpot(dayOffsetFromMonthStart: 0, name: L(.daikanyamaCafe), address: L(.shibuyaTokyo), lat: 35.6490, lon: 139.7031, tags: [tagCafe, tagFood], photoIndex: 0, note: L(.croissantMorning), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 1, name: L(.yoyogiPark), address: L(.shibuyaTokyo), lat: 35.6717, lon: 139.6949, tags: [tagWalk, tagSight], photoIndex: 9, note: L(.sunlitWalk), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 2, name: L(.omotesandoBistro), address: L(.minatoTokyo), lat: 35.6652, lon: 139.7125, tags: [tagFood, tagFriend], photoIndex: 1, note: L(.pastaLunch), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 3, name: L(.kiyosumiRoastery), address: L(.kotoTokyo), lat: 35.6815, lon: 139.8005, tags: [tagCafe, tagStudy], photoIndex: 2, note: L(.matchaReading), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 4, name: L(.marunouchiOffice), address: L(.chiyodaTokyo), lat: 35.6812, lon: 139.7671, tags: [tagWork], photoIndex: 3, note: L(.morningSlides), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 5, name: L(.yuigahamaBeach), address: L(.kamakuraKanagawa), lat: 35.3112, lon: 139.5416, tags: [tagTravel, tagSight], photoIndex: 10, note: L(.kamakuraWeekend), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 6, name: L(.enodenCoast), address: L(.kamakura), lat: 35.3065, lon: 139.5103, tags: [tagTravel, tagSight], photoIndex: 22, note: L(.trainSea), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 7, name: L(.jiyugaokaBakery), address: L(.meguroTokyo), lat: 35.6073, lon: 139.6685, tags: [tagCafe, tagShop], photoIndex: 4, note: L(.strawberryTart), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 8, name: L(.nakameguroDiner), address: L(.meguroTokyo), lat: 35.6443, lon: 139.6991, tags: [tagFood], photoIndex: 5, note: L(.salmonLunch), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 9, name: L(.meguroRiver), address: L(.meguroTokyo), lat: 35.6478, lon: 139.6952, tags: [tagWalk], photoIndex: 11, note: L(.riverSunset), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 10, name: L(.homeDesk), address: L(.setagayaTokyo), lat: 35.6466, lon: 139.6533, tags: [tagWork, tagStudy], photoIndex: 6, note: L(.homeFocus), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 11, name: L(.roppongiMuseum), address: L(.minatoTokyo), lat: 35.6653, lon: 139.7263, tags: [tagSight], photoIndex: 19, note: L(.artExhibition), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 12, name: L(.yokohamaBay), address: L(.yokohama), lat: 35.4550, lon: 139.6313, tags: [tagTravel, tagSight, tagFriend], photoIndex: 14, note: L(.bayBreeze), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 13, name: L(.jimbochoBooks), address: L(.chiyodaTokyo), lat: 35.6959, lon: 139.7576, tags: [tagShop, tagStudy], photoIndex: 20, note: L(.designBooks), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 14, name: L(.komazawaPark), address: L(.setagaya), lat: 35.6266, lon: 139.6615, tags: [tagWalk], photoIndex: 18, note: L(.morningFiveKmNote), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 15, name: L(.yoyogiBakery), address: L(.shibuya), lat: 35.6687, lon: 139.6897, tags: [tagFood, tagShop], photoIndex: 21, note: L(.freshBread), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 16, name: L(.shinjukuGarden), address: L(.shinjuku), lat: 35.6852, lon: 139.7101, tags: [tagSight, tagFriend], photoIndex: 23, note: L(.lawnPicnic), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 17, name: L(.ebisuBistro), address: L(.ebisuTokyo), lat: 35.6467, lon: 139.7101, tags: [tagFood, tagFriend], photoIndex: 8, note: L(.teamCelebration), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 18, name: L(.futakoPark), address: L(.setagaya), lat: 35.6085, lon: 139.6317, tags: [tagWalk], photoIndex: 7, note: L(.coffeeReading), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 19, name: L(.bambooGrove), address: L(.kamakura), lat: 35.3204, lon: 139.5692, tags: [tagTravel, tagSight], photoIndex: 13, note: L(.bambooStroll), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 20, name: L(.odaibaSeaside), address: L(.minatoTokyo), lat: 35.6308, lon: 139.7760, tags: [tagWalk, tagSight], photoIndex: 16, note: L(.seasideWalk), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 21, name: L(.aoyamaFlorist), address: L(.aoyamaTokyo), lat: 35.6645, lon: 139.7142, tags: [tagShop], photoIndex: 26, note: L(.deskFlowers), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 22, name: L(.nezuGarden), address: L(.bunkyoTokyo), lat: 35.7201, lon: 139.7607, tags: [tagSight], photoIndex: 25, note: L(.mossGarden), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 23, name: L(.roppongiDeck), address: L(.roppongiTokyo), lat: 35.6605, lon: 139.7292, tags: [tagSight], photoIndex: 17, note: L(.twilightSkyline), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 24, name: L(.kagurazakaAlley), address: L(.shinjuku), lat: 35.7016, lon: 139.7405, tags: [tagSight], photoIndex: 15, note: L(.rainyAlley), mood: .high, condition: 4),
            ShowcaseSpot(dayOffsetFromMonthStart: 25, name: L(.inokashiraPark), address: L(.musashino), lat: 35.6997, lon: 139.5705, tags: [tagSight, tagWalk], photoIndex: 12, note: L(.pondPhotos), mood: .veryHigh, condition: 5),
            ShowcaseSpot(dayOffsetFromMonthStart: 26, name: L(.hiddenCafe), address: L(.daikanyamaTokyo), lat: 35.6498, lon: 139.7012, tags: [tagCafe, tagWork, tagStudy], photoIndex: 24, note: L(.balancedDay), mood: .veryHigh, condition: 5),
        ]

        var diaryEntriesToSave: [DiaryEntry] = []
        for leadOffset in -6..<0 {
            let d = calendar.date(byAdding: .day, value: leadOffset, to: monthStart)!
            let p = photo(abs(leadOffset) * 3 + 1)
            diaryEntriesToSave.append(DiaryEntry(
                date: d,
                text: L(.steadyDay),
                mood: leadOffset % 2 == 0 ? .high : .veryHigh,
                conditionScore: 4,
                photoPaths: p.map { [$0] } ?? [],
                favoritePhotoPath: p
            ))
        }

        let totalCurrentMonthDays = calendar.range(of: .day, in: .month, for: today)?.count ?? 30
        let fillUpToDayIndex = totalCurrentMonthDays + 5
        for dayIdx in 0...fillUpToDayIndex {
            let entryDate = calendar.date(byAdding: .day, value: dayIdx, to: monthStart)!
            let spot = curatedEntries[dayIdx % curatedEntries.count]
            let photoIdx = dayIdx < curatedEntries.count ? spot.photoIndex : (dayIdx * 5 + 3) % 27
            let mainPhoto = photo(photoIdx)
            var paths: [String] = []
            if let mainPhoto { paths.append(mainPhoto) }
            if dayIdx == daysFromMonthStart || dayIdx == 5 || dayIdx == 12 {
                if let p2 = photo(photoIdx + 1), !paths.contains(p2) { paths.append(p2) }
                if let p3 = photo(photoIdx + 2), !paths.contains(p3) { paths.append(p3) }
            }
            let includeLocation = dayIdx < totalCurrentMonthDays
            let location = DiaryLocation(
                name: spot.name,
                address: spot.address,
                latitude: spot.lat,
                longitude: spot.lon,
                mapItemURL: nil,
                photoPaths: mainPhoto.map { [$0] } ?? [],
                visitTags: spot.tags
            )
            diaryEntriesToSave.append(DiaryEntry(
                date: entryDate,
                text: spot.note,
                mood: spot.mood,
                conditionScore: spot.condition,
                locations: includeLocation ? [location] : [],
                locationName: includeLocation ? spot.name : nil,
                latitude: includeLocation ? spot.lat : nil,
                longitude: includeLocation ? spot.lon : nil,
                photoPaths: paths,
                locationPhotoPaths: includeLocation ? (mainPhoto.map { [$0] } ?? []) : [],
                favoritePhotoPath: mainPhoto
            ))
        }

        let travelPins: [(monthsAgo: Int, dayOffset: Int, name: String, address: String, lat: Double, lon: Double, tags: [String], photoIdx: Int, note: String)] = [
            (1, 3, L(.seongsuCafes), L(.seoul), 37.5445, 127.0560, [tagTravel, tagCafe], 0, L(.seoulWeekend)),
            (1, 4, L(.haeundaeBeach), L(.busan), 35.1587, 129.1604, [tagTravel, tagSight], 10, L(.busanWalk)),
            (2, 10, L(.jiufenStreet), L(.newTaipei), 25.1099, 121.8452, [tagTravel, tagSight], 17, L(.lanterns)),
            (2, 11, L(.yongkangStreet), L(.taipei), 25.0330, 121.5299, [tagTravel, tagFood], 5, L(.mangoIce)),
            (3, 5, L(.victoriaPeak), L(.hongKong), 22.2759, 114.1455, [tagTravel, tagSight], 17, L(.nightView)),
            (4, 14, L(.watArun), L(.bangkok), 13.7437, 100.4889, [tagTravel, tagSight], 11, L(.riversideSunset)),
            (4, 18, L(.marinaBay), L(.singapore), 1.2834, 103.8607, [tagTravel, tagSight], 14, L(.bayfrontWalk)),
            (5, 8, L(.tumonBeach), L(.guam), 13.5112, 144.8058, [tagTravel, tagSight], 10, L(.clearSea)),
            (6, 12, L(.sydneyHarbour), L(.sydney), -33.8568, 151.2153, [tagTravel, tagSight], 14, L(.harbourSky)),
            (2, 22, L(.arashiyama), L(.kyoto), 35.0170, 135.6713, [tagTravel, tagSight], 13, L(.earlyStroll)),
            (3, 18, L(.odoriPark), L(.sapporo), 43.0597, 141.3469, [tagTravel, tagFood], 16, L(.hokkaidoTrip)),
            (5, 20, L(.kouriIsland), L(.okinawa), 26.7064, 128.0185, [tagTravel, tagSight], 10, L(.emeraldDrive)),
        ]
        for pin in travelPins {
            guard let baseMonth = calendar.date(byAdding: .month, value: -pin.monthsAgo, to: monthStart),
                  let entryDate = calendar.date(byAdding: .day, value: pin.dayOffset, to: baseMonth) else { continue }
            let p = photo(pin.photoIdx)
            let loc = DiaryLocation(
                name: pin.name,
                address: pin.address,
                latitude: pin.lat,
                longitude: pin.lon,
                mapItemURL: nil,
                photoPaths: p.map { [$0] } ?? [],
                visitTags: pin.tags
            )
            diaryEntriesToSave.append(DiaryEntry(
                date: entryDate,
                text: pin.note,
                mood: .veryHigh,
                conditionScore: 5,
                locations: [loc],
                locationName: pin.name,
                latitude: pin.lat,
                longitude: pin.lon,
                photoPaths: p.map { [$0] } ?? [],
                locationPhotoPaths: p.map { [$0] } ?? [],
                favoritePhotoPath: p
            ))
        }
        for entry in diaryEntriesToSave {
            modelContext.insert(SDDiaryEntry(domain: entry))
        }

        func timedEvent(_ title: String, dayFromMonthStart: Int, startHour: Int, startMinute: Int = 0, durationMinutes: Int = 60, category: String) -> CalendarEvent {
            let base = calendar.date(byAdding: .day, value: dayFromMonthStart, to: monthStart)!
            let start = calendar.date(bySettingHour: startHour, minute: startMinute, second: 0, of: base)!
            let end = calendar.date(byAdding: .minute, value: durationMinutes, to: start)!
            return CalendarEvent(title: title, startDate: start, endDate: end, calendarName: category)
        }
        func allDayEvent(_ title: String, dayFromMonthStart: Int, spanDays: Int, category: String) -> CalendarEvent {
            let start = calendar.date(byAdding: .day, value: dayFromMonthStart, to: monthStart)!
            let end = calendar.date(byAdding: .day, value: spanDays, to: start)!
            return CalendarEvent(title: title, startDate: start, endDate: end, calendarName: category, isAllDay: true)
        }

        let showcaseEvents: [CalendarEvent] = [
            timedEvent(L(.teamStandup), dayFromMonthStart: daysFromMonthStart, startHour: 9, startMinute: 30, durationMinutes: 30, category: catWork),
            timedEvent(L(.cafeLunch), dayFromMonthStart: daysFromMonthStart, startHour: 12, startMinute: 30, durationMinutes: 60, category: catPersonal),
            timedEvent(L(.designReview), dayFromMonthStart: daysFromMonthStart, startHour: 15, startMinute: 0, durationMinutes: 60, category: catWork),
            timedEvent(L(.eveningRun), dayFromMonthStart: daysFromMonthStart, startHour: 19, startMinute: 0, durationMinutes: 45, category: catHealth),

            timedEvent(L(.morningWalk), dayFromMonthStart: 1, startHour: 7, startMinute: 30, durationMinutes: 30, category: catHealth),
            timedEvent(L(.productMeeting), dayFromMonthStart: 2, startHour: 10, startMinute: 0, durationMinutes: 60, category: catWork),
            timedEvent(L(.lunchWithFriend), dayFromMonthStart: 2, startHour: 12, startMinute: 30, durationMinutes: 90, category: catPersonal),
            timedEvent(L(.englishClass), dayFromMonthStart: 3, startHour: 19, startMinute: 0, durationMinutes: 60, category: catStudy),
            timedEvent(L(.designMeeting), dayFromMonthStart: 4, startHour: 14, startMinute: 0, durationMinutes: 60, category: catWork),
            allDayEvent(L(.beachWeekend), dayFromMonthStart: 5, spanDays: 2, category: catTravel),
            timedEvent(L(.gym), dayFromMonthStart: 7, startHour: 18, startMinute: 30, durationMinutes: 60, category: catHealth),
            timedEvent(L(.specReview), dayFromMonthStart: 8, startHour: 11, startMinute: 0, durationMinutes: 60, category: catWork),
            timedEvent(L(.bookClub), dayFromMonthStart: 9, startHour: 20, startMinute: 0, durationMinutes: 60, category: catStudy),
            timedEvent(L(.dentist), dayFromMonthStart: 10, startHour: 10, startMinute: 30, durationMinutes: 45, category: catHealth),
            timedEvent(L(.museumVisit), dayFromMonthStart: 11, startHour: 14, startMinute: 0, durationMinutes: 120, category: catPersonal),
            allDayEvent(L(.bayExcursion), dayFromMonthStart: 12, spanDays: 1, category: catTravel),
            timedEvent(L(.weeklyRetro), dayFromMonthStart: 13, startHour: 18, startMinute: 0, durationMinutes: 45, category: catWork),
            timedEvent(L(.morningFiveKm), dayFromMonthStart: 14, startHour: 7, startMinute: 0, durationMinutes: 40, category: catHealth),
            timedEvent(L(.releasePrep), dayFromMonthStart: 15, startHour: 15, startMinute: 0, durationMinutes: 90, category: catWork),
            timedEvent(L(.parkPicnic), dayFromMonthStart: 16, startHour: 12, startMinute: 0, durationMinutes: 150, category: catPersonal),
            timedEvent(L(.teamDinner), dayFromMonthStart: 17, startHour: 19, startMinute: 30, durationMinutes: 120, category: catPersonal),
            timedEvent(L(.yoga), dayFromMonthStart: 18, startHour: 19, startMinute: 0, durationMinutes: 60, category: catHealth),
            allDayEvent(L(.hotSprings), dayFromMonthStart: 19, spanDays: 2, category: catTravel),
            timedEvent(L(.presentationPrep), dayFromMonthStart: 21, startHour: 14, startMinute: 0, durationMinutes: 90, category: catWork),
            timedEvent(L(.haircut), dayFromMonthStart: 22, startHour: 13, startMinute: 0, durationMinutes: 90, category: catPersonal),
            timedEvent(L(.languageStudy), dayFromMonthStart: 23, startHour: 20, startMinute: 0, durationMinutes: 45, category: catStudy),
            timedEvent(L(.gym), dayFromMonthStart: 24, startHour: 18, startMinute: 30, durationMinutes: 60, category: catHealth),
            timedEvent(L(.monthlyReview), dayFromMonthStart: 25, startHour: 16, startMinute: 0, durationMinutes: 60, category: catWork),
            allDayEvent(L(.kyotoWeekend), dayFromMonthStart: min(totalCurrentMonthDays - 2, daysFromMonthStart + 1), spanDays: 2, category: catTravel),

            timedEvent(L(.weeklyMeeting), dayFromMonthStart: daysFromMonthStart + 4, startHour: 10, startMinute: 0, durationMinutes: 60, category: catWork),
            timedEvent(L(.gym), dayFromMonthStart: daysFromMonthStart + 4, startHour: 19, startMinute: 0, durationMinutes: 60, category: catHealth),
            timedEvent(L(.cafeStudy), dayFromMonthStart: daysFromMonthStart + 5, startHour: 14, startMinute: 0, durationMinutes: 90, category: catStudy),
            timedEvent(L(.designReview), dayFromMonthStart: daysFromMonthStart + 6, startHour: 15, startMinute: 0, durationMinutes: 60, category: catWork),
            timedEvent(L(.dinnerOut), dayFromMonthStart: daysFromMonthStart + 7, startHour: 19, startMinute: 30, durationMinutes: 120, category: catPersonal),
            allDayEvent(L(.mountainTrip), dayFromMonthStart: daysFromMonthStart + 8, spanDays: 2, category: catTravel),
            timedEvent(L(.morningRun), dayFromMonthStart: daysFromMonthStart + 10, startHour: 7, startMinute: 0, durationMinutes: 40, category: catHealth),
            timedEvent(L(.planning), dayFromMonthStart: daysFromMonthStart + 11, startHour: 11, startMinute: 0, durationMinutes: 60, category: catWork),
            timedEvent(L(.englishLesson), dayFromMonthStart: daysFromMonthStart + 12, startHour: 20, startMinute: 0, durationMinutes: 60, category: catStudy),
            timedEvent(L(.yoga), dayFromMonthStart: daysFromMonthStart + 13, startHour: 18, startMinute: 30, durationMinutes: 60, category: catHealth),
            timedEvent(L(.yearEndParty), dayFromMonthStart: daysFromMonthStart + 14, startHour: 19, startMinute: 0, durationMinutes: 150, category: catPersonal),
            allDayEvent(L(.artExpo), dayFromMonthStart: daysFromMonthStart + 15, spanDays: 2, category: catPersonal),
            timedEvent(L(.weeklyRetro), dayFromMonthStart: daysFromMonthStart + 17, startHour: 17, startMinute: 0, durationMinutes: 45, category: catWork),
            timedEvent(L(.bookClub), dayFromMonthStart: daysFromMonthStart + 18, startHour: 20, startMinute: 0, durationMinutes: 60, category: catStudy),
            timedEvent(L(.gym), dayFromMonthStart: daysFromMonthStart + 19, startHour: 19, startMinute: 0, durationMinutes: 60, category: catHealth),
            timedEvent(L(.teamLunch), dayFromMonthStart: daysFromMonthStart + 20, startHour: 12, startMinute: 30, durationMinutes: 60, category: catPersonal),
            allDayEvent(L(.holidayTrip), dayFromMonthStart: daysFromMonthStart + 21, spanDays: 2, category: catTravel),
        ]
        for event in showcaseEvents {
            modelContext.insert(SDCalendarEvent(domain: event))
        }

        let showcaseTasks: [Task] = [
            Task(title: L(.finishSlides), detail: L(.finalCheck), startDate: today, endDate: today, priority: .high, isCompleted: false),
            Task(title: L(.confirmHotel), detail: L(.arrivalTime), startDate: today, endDate: today, priority: .medium, isCompleted: false),
            Task(title: L(.replyEmail), startDate: today, endDate: today, priority: .low, isCompleted: true),
            Task(title: L(.organizePhotos), startDate: day(1), endDate: day(2), priority: .medium, isCompleted: false),
        ]
        for task in showcaseTasks {
            modelContext.insert(SDTask(domain: task))
        }

        let memoText = L(.weekendMemo)
        modelContext.insert(SDMemoPad(text: memoText, lastUpdatedAt: today))

        let showcaseHabits: [Habit] = [
            Habit(title: L(.morningWalk), iconName: "figure.walk", colorHex: "#0EA5E9", schedule: .daily, createdAt: day(-160)),
            Habit(title: L(.readHabit), iconName: "book.fill", colorHex: "#22C55E", schedule: .daily, createdAt: day(-160)),
            Habit(title: L(.meditateHabit), iconName: "brain.head.profile", colorHex: "#8B5CF6", schedule: .daily, createdAt: day(-160)),
            Habit(title: L(.workoutHabit), iconName: "flame.fill", colorHex: "#F97316", schedule: .weekdays, createdAt: day(-160)),
            Habit(title: L(.waterHabit), iconName: "drop.fill", colorHex: "#06B6D4", schedule: .daily, createdAt: day(-160)),
        ]
        for (idx, habit) in showcaseHabits.enumerated() {
            let sd = SDHabit(domain: habit)
            sd.orderIndex = idx
            modelContext.insert(sd)
        }

        for offset in -150...0 {
            let d = day(offset)
            for (hIdx, habit) in showcaseHabits.enumerated() where habit.schedule.isActive(on: d) {
                let completed: Bool
                if offset >= -14 && hIdx < 2 {
                    completed = true
                } else if offset >= -7 && hIdx == 2 {
                    completed = true
                } else if offset == 0 && hIdx == 4 {
                    completed = false
                } else {
                    let hash = abs((offset * 31) ^ (hIdx * 17 + 7)) % 10
                    completed = hash < 8
                }
                modelContext.insert(SDHabitRecord(domain: HabitRecord(habitID: habit.id, date: d, isCompleted: completed)))
            }
        }

        let showcaseAnniversaries: [Anniversary] = [
            Anniversary(title: L(.okinawaTrip), targetDate: day(42), type: .countdown, repeatsYearly: false,
                        startDate: day(-60), startLabel: L(.booked), endLabel: L(.untilDeparture)),
            Anniversary(title: L(.languageExam), targetDate: day(24), type: .countdown, repeatsYearly: false,
                        startDate: day(-90), startLabel: L(.studyStart), endLabel: L(.untilExam)),
            Anniversary(title: L(.birthday), targetDate: day(18), type: .countdown, repeatsYearly: true),
            Anniversary(title: L(.usingLifelify), targetDate: calendar.date(byAdding: .year, value: -1, to: today)!,
                        type: .since, repeatsYearly: true),
            Anniversary(title: L(.parisGoal), targetDate: day(85), type: .countdown, repeatsYearly: false,
                        startDate: day(-120), startLabel: L(.savingStart), endLabel: L(.untilGoal)),
        ]
        for (idx, ann) in showcaseAnniversaries.enumerated() {
            let sd = SDAnniversary(domain: ann)
            sd.orderIndex = idx
            modelContext.insert(sd)
        }

        for offset in -13...0 {
            let d = day(offset)
            var summary = HealthSummary(date: d)
            let wave = [0, 650, -300, 900, 1400, 400, -200, 1100, 800, 500, 1600, 300, 950, 1220][offset + 13]
            summary.steps = 8_200 + wave
            summary.sleepHours = [7.2, 6.8, 7.5, 7.1, 7.8, 8.1, 7.4, 7.0, 7.6, 7.3, 7.9, 7.2, 7.5, 7.7][offset + 13]
            summary.activeEnergy = Double(380 + ((offset + 13) % 5) * 35)
            summary.moveMinutes = Double(52 + ((offset + 13) % 4) * 6)
            summary.exerciseMinutes = Double(32 + ((offset + 13) % 4) * 5)
            summary.standHours = Double(11 + ((offset + 13) % 2))
            summary.activeEnergyGoal = 450
            summary.moveMinutesGoal = 60
            summary.exerciseMinutesGoal = 30
            summary.standHoursGoal = 12.0
            summary.fitnessMoveMode = .energy
            summary.weatherCondition = L(.sunny)
            summary.highTemperature = 21
            summary.lowTemperature = 12
            summary.sleepEnd = calendar.date(bySettingHour: 7, minute: 5, second: 0, of: d)
            summary.sleepStart = summary.sleepEnd?.addingTimeInterval(-((summary.sleepHours ?? 7.5) * 3_600 + 600))
            if let start = summary.sleepStart, let end = summary.sleepEnd {
                let s1 = start.addingTimeInterval(2_400)
                let s2 = s1.addingTimeInterval(5_400)
                let s3 = s2.addingTimeInterval(4_800)
                let s4 = s3.addingTimeInterval(600)
                let s5 = s4.addingTimeInterval(4_500)
                let s6 = s5.addingTimeInterval(4_200)
                summary.sleepStages = [
                    SleepStage(start: start, end: s1, stage: .core),
                    SleepStage(start: s1, end: s2, stage: .deep),
                    SleepStage(start: s2, end: s3, stage: .core),
                    SleepStage(start: s3, end: s4, stage: .awake),
                    SleepStage(start: s4, end: s5, stage: .rem),
                    SleepStage(start: s5, end: s6, stage: .deep),
                    SleepStage(start: s6, end: end, stage: .core),
                ]
            }
            modelContext.insert(SDHealthSummary(domain: summary))
        }

        let letterPhoto1 = photo(10).map { [$0] } ?? []
        let letterPhoto2 = photo(13).map { [$0] } ?? []
        let showcaseLetters: [Letter] = [
            Letter(
                content: L(.futureLetter),
                photoPaths: letterPhoto1,
                createdAt: calendar.date(byAdding: .year, value: -1, to: today)!,
                deliveryType: .fixed,
                deliveryDate: today.addingTimeInterval(-3_600),
                status: .sealed,
                openedAt: nil,
                dismissedFromHome: false
            ),
            Letter(
                content: L(.coastalLetter),
                photoPaths: letterPhoto1,
                createdAt: day(-180),
                deliveryType: .fixed,
                deliveryDate: day(-14),
                status: .opened,
                openedAt: day(-14),
                dismissedFromHome: true
            ),
            Letter(
                content: L(.habitLetter),
                photoPaths: letterPhoto2,
                createdAt: day(-90),
                deliveryType: .fixed,
                deliveryDate: day(-3),
                status: .opened,
                openedAt: day(-3),
                dismissedFromHome: true
            ),
        ]
        for letter in showcaseLetters {
            modelContext.insert(SDLetter(domain: letter))
        }

        let supermarket = ShoppingPlace(name: L(.grocery), orderIndex: 0)
        let drugstore = ShoppingPlace(name: L(.pharmacy), orderIndex: 1)
        let stationery = ShoppingPlace(name: L(.stationery), orderIndex: 2)
        for place in [supermarket, drugstore, stationery] {
            modelContext.insert(SDShoppingPlace(id: place.id, name: place.name, orderIndex: place.orderIndex))
        }
        let shoppingItems: [ShoppingItem] = [
            ShoppingItem(title: L(.milk), note: L(.wholeMilk), placeID: supermarket.id, createdAt: today),
            ShoppingItem(title: L(.sourdough), note: L(.oneLoaf), placeID: supermarket.id, createdAt: today.addingTimeInterval(1)),
            ShoppingItem(title: L(.avocados), note: L(.twoRipe), placeID: supermarket.id, createdAt: today.addingTimeInterval(2)),
            ShoppingItem(title: L(.coffeeBeans), note: L(.mediumRoast), placeID: supermarket.id, createdAt: today.addingTimeInterval(3)),
            ShoppingItem(title: L(.tomatoes), placeID: supermarket.id, createdAt: today.addingTimeInterval(4)),
            ShoppingItem(title: L(.toner), note: L(.refillPack), placeID: drugstore.id, createdAt: today.addingTimeInterval(5)),
            ShoppingItem(title: L(.toothbrush), placeID: drugstore.id, createdAt: today.addingTimeInterval(6)),
            ShoppingItem(title: L(.handCream), placeID: drugstore.id, createdAt: today.addingTimeInterval(7)),
            ShoppingItem(title: L(.gridNotebook), placeID: stationery.id, createdAt: today.addingTimeInterval(8)),
            ShoppingItem(title: L(.penRefill), note: L(.blackInk), placeID: stationery.id, createdAt: today.addingTimeInterval(9)),
        ]
        for item in shoppingItems {
            modelContext.insert(SDShoppingItem(domain: item))
        }

        do {
            try modelContext.save()
            tasks = try modelContext.fetch(FetchDescriptor<SDTask>()).map { Task(sd: $0) }
            let reloadedDiaries = try modelContext.fetch(FetchDescriptor<SDDiaryEntry>()).map { DiaryEntry(sd: $0) }
            diaryEntries = Self.normalizeDiaryEntries(reloadedDiaries)
            habits = try modelContext.fetch(FetchDescriptor<SDHabit>(sortBy: [SortDescriptor(\.orderIndex)])).map { Habit(sd: $0) }
            habitRecords = try modelContext.fetch(FetchDescriptor<SDHabitRecord>()).map { HabitRecord(sd: $0) }
            anniversaries = try modelContext.fetch(FetchDescriptor<SDAnniversary>(sortBy: [SortDescriptor(\.orderIndex)])).map { Anniversary(sd: $0) }
            try reloadSimulatorDemoHealthSummaries()
            calendarEvents = try modelContext.fetch(FetchDescriptor<SDCalendarEvent>()).map { CalendarEvent(sd: $0) }
            if let memo = try modelContext.fetch(FetchDescriptor<SDMemoPad>()).first { memoPad = MemoPad(sd: memo) }
            letters = try modelContext.fetch(FetchDescriptor<SDLetter>()).map { Letter(sd: $0) }
            try shoppingStore.reload()
            eventsCache.removeAll()
            UserDefaults.standard.set(true, forKey: InitialPermissionsState.completedKey)
            UserDefaults.standard.set(true, forKey: WallpaperCalendarAnnouncementState.hasSeenKey)
            UserDefaults.standard.set(true, forKey: "hasSeenLetterWelcome")
            UserDefaults.standard.set(true, forKey: "showMoodOnReviewCalendar")
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            AppLogger.data.error("ASO showcase save failed: \(error)")
        }
    }
}

/// Renders the actual WallpaperCalendarRenderView on the simulator lock screen layout
/// for authentic App Store screenshot capture.
struct ASOWallpaperLockScreenCaptureView: View {
    @State private var snapshot: WallpaperCalendarSnapshot?
    private let settings = WallpaperCalendarSettings(
        layoutPreset: .standard,
        privacyMode: .details,
        appearance: .dark
    )

    private var backgroundImage: UIImage? {
        let url = ASOScreenshotShowcase.photoSourceDirectory.appendingPathComponent("photo_18.jpg")
        return UIImage(contentsOfFile: url.path)
    }

    var body: some View {
        ZStack {
            if let snapshot {
                WallpaperCalendarRenderView(
                    snapshot: snapshot,
                    settings: settings,
                    backgroundImage: backgroundImage,
                    isDarkAppearance: true
                )
                .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()
            }

            VStack(spacing: 2) {
                Text(lockDateString)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 1)
                Text("9:41")
                    .font(.system(size: 102, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 2)
                Spacer()
                HStack {
                    lockCircleButton(systemName: "flashlight.off.fill")
                    Spacer()
                    lockCircleButton(systemName: "camera.fill")
                }
                .padding(.horizontal, 46)
                .padding(.bottom, 34)
            }
            .padding(.top, 56)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            snapshot = try? WallpaperCalendarRenderer().makePreviewSnapshot(settings: settings, now: Date())
        }
    }

    private var lockDateString: String {
        let lang = ASOShowcaseLang.current
        let f = DateFormatter()
        f.locale = Locale(identifier: lang.localeIdentifier)
        f.setLocalizedDateFormatFromTemplate("MMMMEEEEd")
        return f.string(from: Date())
    }

    private func lockCircleButton(systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 21, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 50, height: 50)
            .background(.ultraThinMaterial, in: Circle())
            .environment(\.colorScheme, .dark)
    }
}

/// Renders exact 1:1 replicas of the three LifelogWidgets (systemMedium 364x170pt)
/// using the real widget layout metrics, SF Symbols, rounded fonts, and showcase store data.
struct ASOWidgetShowcaseView: View {
    let store: AppDataStore

    private let widgetWidth: CGFloat = 364
    private let widgetHeight: CGFloat = 170

    var body: some View {
        ZStack {
            Color(red: 0.94, green: 0.96, blue: 0.99).ignoresSafeArea()
            VStack(spacing: 28) {
                scheduleMediumWidget
                    .frame(width: widgetWidth, height: widgetHeight)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                habitMediumWidget
                    .frame(width: widgetWidth, height: widgetHeight)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))

                anniversaryMediumWidget
                    .frame(width: widgetWidth, height: widgetHeight)
                    .background(Color(uiColor: .systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
        }
        .preferredColorScheme(.light)
    }

    private var scheduleMediumWidget: some View {
        let lang = ASOShowcaseLang.current
        let today = Calendar.current.startOfDay(for: Date())
        let cal = Calendar.current
        let month = ScheduleMonth(
            containing: today,
            eventIntervals: store.calendarEvents.compactMap { e in
                e.endDate > e.startDate ? DateInterval(start: e.startDate, end: e.endDate) : nil
            },
            calendar: CalendarWeekStart.sunday.calendar
        )
        let todayEvents = store.events(on: today).prefix(3)
        let todayTask = store.tasks.first(where: { !$0.isCompleted })
        let headerFormatter: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: lang.localeIdentifier)
            f.setLocalizedDateFormatFromTemplate("MMMEd")
            return f
        }()
        let timeFormatter: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: lang.localeIdentifier)
            f.timeStyle = .short
            return f
        }()
        let weekdaySymbols = lang.weekdaySymbols

        return HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(headerFormatter.string(from: today))
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .lineLimit(1)

                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(todayEvents.enumerated()), id: \.element.id) { idx, event in
                        HStack(alignment: .top, spacing: 7) {
                            Circle()
                                .fill(CategoryPalette.color(for: event.calendarName))
                                .frame(width: 6, height: 6)
                                .padding(.top, 4)
                            VStack(alignment: .leading, spacing: 0) {
                                Text(event.title)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .lineLimit(1)
                                HStack(spacing: 3) {
                                    Image(systemName: "clock")
                                        .font(.system(size: 8, weight: .semibold))
                                    Text("\(timeFormatter.string(from: event.startDate))-\(timeFormatter.string(from: event.endDate))")
                                        .font(.system(size: 10, weight: .regular, design: .rounded).monospacedDigit())
                                }
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 2)
                        if idx < todayEvents.count - 1 || todayTask != nil {
                            Divider().padding(.leading, 12)
                        }
                    }
                    if let task = todayTask {
                        HStack(alignment: .top, spacing: 7) {
                            Image(systemName: "circle")
                                .font(.system(size: 10, weight: .regular))
                                .foregroundStyle(.red)
                                .padding(.top, 2)
                            Text(task.title)
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .lineLimit(1)
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 2)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            Divider()

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        Text(weekdaySymbols[i])
                            .font(.system(size: 9, weight: .medium, design: .rounded))
                            .foregroundStyle(i == 0 ? .red.opacity(0.8) : (i == 6 ? .blue.opacity(0.8) : .primary.opacity(0.85)))
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 19)

                VStack(spacing: 0) {
                    ForEach(0..<month.weekCount, id: \.self) { week in
                        HStack(spacing: 0) {
                            ForEach(0..<7, id: \.self) { wd in
                                if let d = month.dates[week * 7 + wd] {
                                    let isToday = cal.isDate(d, inSameDayAs: today)
                                    let hasEv = month.daysWithEvents.contains(d)
                                    let dayNum = cal.component(.day, from: d)
                                    let wdNum = cal.component(.weekday, from: d)
                                    VStack(spacing: 0) {
                                        Text("\(dayNum)")
                                            .font(.system(size: 10, weight: isToday ? .bold : .medium, design: .rounded))
                                            .monospacedDigit()
                                            .foregroundStyle(isToday ? .white : (wdNum == 1 ? .red.opacity(0.8) : (wdNum == 7 ? .blue.opacity(0.8) : .primary.opacity(0.85))))
                                            .frame(width: 17, height: 17)
                                            .background(isToday ? Circle().fill(Color.accentColor) : nil)
                                        Circle()
                                            .fill(Color.accentColor)
                                            .frame(width: 3, height: 3)
                                            .opacity(hasEv ? 1 : 0)
                                    }
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                } else {
                                    Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
    }

    private var habitMediumWidget: some View {
        let lang = ASOShowcaseLang.current
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let weekday = cal.component(.weekday, from: today)
        let weekStart = cal.date(byAdding: .day, value: -(weekday - 1), to: today)!
        let activeHabits = Array(store.habits.prefix(5))
        let dayLabels = lang.weekdaySymbols
        let palette = HabitContributionPalette.colors(for: .light)
        let weeks = 11

        return HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 3) {
                    Spacer().frame(width: 18)
                    ForEach(Array(dayLabels.enumerated()), id: \.offset) { _, label in
                        Text(label)
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 14)

                VStack(alignment: .leading, spacing: 7) {
                    ForEach(activeHabits) { habit in
                        let tint = Color(hex: habit.colorHex) ?? .accentColor
                        HStack(spacing: 3) {
                            Image(systemName: habit.iconName)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(tint)
                                .frame(width: 18, height: 18)
                            ForEach(0..<7, id: \.self) { offset in
                                let d = cal.date(byAdding: .day, value: offset, to: weekStart)!
                                let done = store.habitRecords.contains { $0.habitID == habit.id && $0.isCompleted && cal.isDate($0.date, inSameDayAs: d) }
                                ZStack {
                                    Circle()
                                        .strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1)
                                    if done {
                                        Circle().fill(tint)
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 8, weight: .bold))
                                            .foregroundStyle(.white)
                                    }
                                }
                                .frame(width: 14, height: 14)
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 18)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)

            VStack(spacing: 0) {
                Spacer().frame(height: 20)
                HStack(alignment: .top, spacing: 3) {
                    ForEach(0..<weeks, id: \.self) { w in
                        VStack(spacing: 3) {
                            ForEach(0..<7, id: \.self) { r in
                                let dayOffset = (w - (weeks - 1)) * 7 + (r - (weekday - 1))
                                let d = cal.date(byAdding: .day, value: dayOffset, to: today)!
                                let isFuture = d > today
                                let isToday = cal.isDate(d, inSameDayAs: today)
                                let completedCount = isFuture ? 0 : store.habitRecords.filter { $0.isCompleted && cal.isDate($0.date, inSameDayAs: d) }.count
                                let level = isFuture ? 0 : min(4, completedCount)
                                RoundedRectangle(cornerRadius: 2.5)
                                    .fill(palette[level])
                                    .frame(width: 12.5, height: 12.5)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 2.5)
                                            .stroke(isToday ? Color.black.opacity(0.5) : .clear, lineWidth: isToday ? 1.2 : 0)
                                    )
                            }
                        }
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .padding(12)
    }

    private var anniversaryMediumWidget: some View {
        let lang = ASOShowcaseLang.current
        let progress: Double = 60.0 / 102.0
        let title = lang.pick(.okinawaTrip)
        let elapsed = lang.pick(.bookingElapsed)
        let prefix = lang.pick(.remainingPrefix)
        let suffix = lang.pick(.daysUnit)
        let endLabel = lang.pick(.untilDeparture)
        let locale = Locale(identifier: lang.localeIdentifier)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let booked = calendar.date(byAdding: .day, value: -60, to: today)!
        let departure = calendar.date(byAdding: .day, value: 42, to: today)!
        let dateStyle = Date.FormatStyle(date: .numeric, time: .omitted, locale: locale)
        let dateRange = "\(booked.formatted(dateStyle)) → \(departure.formatted(dateStyle))"

        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                    Text(elapsed)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        if !prefix.isEmpty {
                            Text(prefix)
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                        Text("42")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text(suffix)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    Text(endLabel)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.secondary.opacity(0.2))
                    Capsule().fill(Color.orange).frame(width: proxy.size.width * progress)
                }
            }
            .frame(height: 8)

            HStack {
                Text(dateRange)
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
                Spacer()
                Text(progress.formatted(.percent.precision(.fractionLength(0)).locale(locale)))
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
    }
}
#endif
