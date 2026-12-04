import Foundation
import Photos
import SwiftUI
import XCTest
@testable import lifelify

final class YearInReviewLocalizationTests: XCTestCase {
    private struct Catalog: Decodable {
        struct Entry: Decodable {
            struct Translation: Decodable {
                struct Unit: Decodable {
                    let state: String
                    let value: String
                }
                let stringUnit: Unit
            }
            let localizations: [String: Translation]
        }
        let sourceLanguage: String
        let strings: [String: Entry]
    }

    func testCatalog_everyKeyHasThirteenCompleteTranslationsAndMatchingFormats() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let data = try Data(contentsOf: root.appending(path: "lifelog/YearInReview.xcstrings"))
        let catalog = try JSONDecoder().decode(Catalog.self, from: data)
        let locales = Set(["ja", "en", "ko", "zh-Hans", "zh-Hant", "de", "fr", "es", "pt-BR", "th", "it", "vi", "id"])
        XCTAssertEqual(catalog.sourceLanguage, "ja")
        XCTAssertTrue(Set(YearInReviewL10n.allCases.map(\.rawValue)).isSubset(of: catalog.strings.keys))
        XCTAssertEqual(catalog.strings["choosePhoto"]?.localizations["ja"]?.stringUnit.value, "背景にする写真を選ぶ")
        let invitation = try XCTUnwrap(catalog.strings["letterInvitation"])
        XCTAssertEqual(invitation.localizations["ja"]?.stringUnit.value, "%@年の自分に、手紙を書いてみませんか？")
        XCTAssertEqual(invitation.localizations["en"]?.stringUnit.value, "Would you like to write a letter to your %@ self?")
        let greeting = try XCTUnwrap(catalog.strings["coverGreeting"])
        XCTAssertEqual(greeting.localizations["ja"]?.stringUnit.value, "%@年の振り返りが届いています。")
        XCTAssertEqual(greeting.localizations["en"]?.stringUnit.value, "Your %@ review has arrived.")
        let subgreeting = try XCTUnwrap(catalog.strings["coverSubgreeting"])
        XCTAssertEqual(subgreeting.localizations["ja"]?.stringUnit.value, "どんな一年だったか、一緒に振り返ってみましょう。")
        XCTAssertEqual(subgreeting.localizations["en"]?.stringUnit.value, "Let’s look back at the year you lived together.")
        for kind in YearInReviewPersonalityKind.allCases {
            XCTAssertNotNil(catalog.strings[kind.rawValue])
            XCTAssertNotNil(catalog.strings[kind.rawValue + "Detail"])
        }
        for (key, entry) in catalog.strings {
            XCTAssertEqual(Set(entry.localizations.keys), locales, key)
            let original = try XCTUnwrap(entry.localizations["ja"]?.stringUnit.value)
            for (locale, translation) in entry.localizations {
                let unit = translation.stringUnit
                XCTAssertEqual(unit.state, "translated", "\(key) \(locale)")
                XCTAssertFalse(unit.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(key) \(locale)")
                XCTAssertEqual(try signature(unit.value), try signature(original), "\(key) \(locale)")
            }
        }
    }

    func testMotion_boundsEasingAndAccessibleCompletion() {
        func progress(_ elapsed: Double) -> Double {
            YearInReviewMotion.progress(elapsed: elapsed, delay: 1, duration: 2, reduceMotion: false)
        }
        XCTAssertEqual(progress(-5), 0)
        XCTAssertEqual(progress(1), 0)
        XCTAssertEqual(progress(2), 0.875)
        XCTAssertEqual(progress(8), 1)
        XCTAssertEqual(YearInReviewMotion.progress(elapsed: 1, delay: 1, duration: 0, reduceMotion: false), 1)
        XCTAssertEqual(YearInReviewMotion.progress(elapsed: 0, delay: 5, duration: 1, reduceMotion: true), 1)
        for target in [0, 10, -10, Int.max, Int.min] {
            XCTAssertEqual(YearInReviewMotion.animatedInt(target, elapsed: 0, delay: 1, reduceMotion: false), 0)
            XCTAssertEqual(YearInReviewMotion.animatedInt(target, elapsed: 5, delay: 1, reduceMotion: false), target)
            XCTAssertEqual(YearInReviewMotion.animatedInt(target, elapsed: 0, delay: 1, reduceMotion: true), target)
        }
        XCTAssertEqual(YearInReviewMotion.animatedInt(80, elapsed: 0.5, delay: 0, duration: 1, reduceMotion: false), 70)
        XCTAssertEqual(YearInReviewMotion.animatedDouble(2.5, elapsed: 0, delay: 3, reduceMotion: true), 2.5)
        // Large numbers use ease-in-out quartic: slow start, rapid middle, slow landing.
        let earlyStep = YearInReviewMotion.animatedInt(1_000_000, elapsed: 0.2, delay: 0, duration: 1, reduceMotion: false)
        let midLow = YearInReviewMotion.animatedInt(1_000_000, elapsed: 0.4, delay: 0, duration: 1, reduceMotion: false)
        let midHigh = YearInReviewMotion.animatedInt(1_000_000, elapsed: 0.6, delay: 0, duration: 1, reduceMotion: false)
        let lateStep = YearInReviewMotion.animatedInt(1_000_000, elapsed: 0.8, delay: 0, duration: 1, reduceMotion: false)
        XCTAssertGreaterThan(midHigh - midLow, earlyStep)
        XCTAssertGreaterThan(midHigh - midLow, 1_000_000 - lateStep)
        XCTAssertEqual(YearInReviewMotion.animatedInt(1_000_000, elapsed: 0.5, delay: 0, duration: 1, reduceMotion: false), 500_000)
        XCTAssertEqual(YearInReviewMotion.animatedDouble(2_000, elapsed: 0.5, delay: 0, duration: 1, reduceMotion: false), 1_000, accuracy: 0.001)
    }

    func testCoverPhase_greetsBeforeHighlightsAndShowsAccessibleSummaryImmediately() {
        for elapsed in [0.0, 1.35, 3.1.nextDown] {
            XCTAssertEqual(YearInReviewCoverSlideView.phase(for: elapsed, reduceMotion: false), .greeting)
        }
        for elapsed in [3.1, 3.35, 9.5] {
            XCTAssertEqual(YearInReviewCoverSlideView.phase(for: elapsed, reduceMotion: false), .highlights)
        }
        XCTAssertEqual(YearInReviewCoverSlideView.phase(for: 0, reduceMotion: true), .highlights)
    }

    @MainActor func testCoverAnimations_flipYearIn3DAndGlideHeaderWithoutJumpingOnDataArrival() {
        let start = YearInReviewCoverSlideView.yearEntrance(elapsed: 0, reduceMotion: false)
        XCTAssertEqual(start.angle, -360)
        XCTAssertEqual(start.scale, 0.55)
        XCTAssertEqual(start.opacity, 0)

        let early = YearInReviewCoverSlideView.yearEntrance(elapsed: 0.25, reduceMotion: false)
        XCTAssertGreaterThan(early.angle, -360)
        XCTAssertLessThan(early.angle, 0)
        XCTAssertEqual(early.opacity, 1, accuracy: 0.0001)

        let rebound = YearInReviewCoverSlideView.yearEntrance(elapsed: 0.72, reduceMotion: false)
        XCTAssertGreaterThan(rebound.angle, 0)
        XCTAssertLessThan(rebound.angle, 15)

        let landed = YearInReviewCoverSlideView.yearEntrance(elapsed: 1.0, reduceMotion: false)
        XCTAssertEqual(landed, .init(angle: 0, scale: 1, opacity: 1))
        XCTAssertEqual(YearInReviewCoverSlideView.yearEntrance(elapsed: 0, reduceMotion: true), .init(angle: 0, scale: 1, opacity: 1))

        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 0.5, hasHighlights: true, reduceMotion: false), 0)
        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 3.1, hasHighlights: true, reduceMotion: false), 0)
        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 4.5, hasHighlights: false, reduceMotion: false), 0)
        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 3.4, hasHighlights: true, reduceMotion: false), 0.5, accuracy: 0.0001)
        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 3.7, hasHighlights: true, reduceMotion: false), 1)
        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 0, hasHighlights: true, reduceMotion: true), 1)
        XCTAssertEqual(YearInReviewCoverSlideView.transitionProgress(elapsed: 0, hasHighlights: false, reduceMotion: true), 0)

        let sampleHighlights: [YearInReviewCoverHighlight] = [
            .events(277), .tasks(134), .habits(600), .diaryDays(210), .photos(88), .spots(45), .steps(2_100_000)
        ]
        let date = Date(timeIntervalSinceReferenceDate: 0)
        let coverData = YearInReviewCoverData(year: 2026, activeDaysCount: 320, periodStart: date, periodEnd: date,
                                              isYearInProgress: false, highlights: sampleHighlights)
        let openingLoading = YearInReviewStoryOpeningState()
        var openingReady = YearInReviewStoryOpeningState()
        _ = openingReady.receive(slideCount: 16, elapsed: 0.5)
        func height(data: YearInReviewCoverData?, opening: YearInReviewStoryOpeningState, elapsed: TimeInterval) -> CGFloat {
            let view = YearInReviewCoverSlideView(year: 2026, data: data, opening: opening)
                .environment(\.reviewMotion, YearInReviewMotion(elapsed: elapsed, reduceMotion: false))
                .environment(\.dynamicTypeSize, .large)
            return UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: 327, height: 10_000)).height
        }
        let heightBeforeData = height(data: nil, opening: openingLoading, elapsed: 1.5)
        let heightWhileWaiting = height(data: nil, opening: openingLoading, elapsed: 3.1)
        let heightAfterData = height(data: coverData, opening: openingReady, elapsed: 1.5)
        XCTAssertEqual(heightBeforeData, heightWhileWaiting, accuracy: 0.5)
        XCTAssertEqual(heightBeforeData, heightAfterData, accuracy: 0.5)

        let heightMidGlide = height(data: coverData, opening: openingReady, elapsed: 3.4)
        let heightSettled = height(data: coverData, opening: openingReady, elapsed: 3.7)
        XCTAssertGreaterThan(heightMidGlide, heightAfterData)
        XCTAssertLessThan(heightMidGlide, heightSettled)
        XCTAssertEqual(heightMidGlide, (heightAfterData + heightSettled) / 2, accuracy: 1.0)
    }

    func testClosingRoll_splitsChangedTrailingDigitsAndRollsSmoothlyIntoNextYear() {
        typealias RollParts = YearInReviewClosingSlideView.YearRollParts
        XCTAssertEqual(YearInReviewClosingSlideView.yearRollSplit(from: 2026, to: 2027),
                       RollParts(prefix: "202", oldSuffix: "6", newSuffix: "7"))
        XCTAssertEqual(YearInReviewClosingSlideView.yearRollSplit(from: 2029, to: 2030),
                       RollParts(prefix: "20", oldSuffix: "29", newSuffix: "30"))
        XCTAssertEqual(YearInReviewClosingSlideView.yearRollSplit(from: 1999, to: 2000),
                       RollParts(prefix: "", oldSuffix: "1999", newSuffix: "2000"))
        XCTAssertEqual(YearInReviewClosingSlideView.yearRollSplit(from: 999, to: 1000),
                       RollParts(prefix: "", oldSuffix: "999", newSuffix: "1000"))
        XCTAssertEqual(YearInReviewClosingSlideView.yearRollSplit(from: 2026, to: 2026),
                       RollParts(prefix: "2026", oldSuffix: "", newSuffix: ""))

        XCTAssertEqual(YearInReviewClosingSlideView.rollProgress(elapsed: 0, reduceMotion: false), 0)
        XCTAssertEqual(YearInReviewClosingSlideView.rollProgress(elapsed: 0.75, reduceMotion: false), 0)
        let mid = YearInReviewClosingSlideView.rollProgress(elapsed: 1.03, reduceMotion: false)
        XCTAssertGreaterThan(mid, 0.3)
        XCTAssertLessThan(mid, 0.8)
        let peak = YearInReviewClosingSlideView.rollProgress(elapsed: 1.3125, reduceMotion: false)
        XCTAssertEqual(peak, 1.06, accuracy: 0.001)
        XCTAssertEqual(YearInReviewClosingSlideView.rollProgress(elapsed: 1.5, reduceMotion: false), 1)
        XCTAssertEqual(YearInReviewClosingSlideView.rollProgress(elapsed: 3.0, reduceMotion: false), 1)
        XCTAssertEqual(YearInReviewClosingSlideView.rollProgress(elapsed: 0, reduceMotion: true), 1)
    }

    func testOpening_fastReportKeepsClockAndNeverWaits() {
        var opening = YearInReviewStoryOpeningState()
        XCTAssertFalse(opening.showsWaiting(elapsed: 0, manual: false))
        XCTAssertFalse(opening.showsWaiting(elapsed: 1.25, manual: false))
        XCTAssertEqual(opening.receive(slideCount: 16, elapsed: 1.25), .continuePlaying)
        XCTAssertEqual(opening.displayElapsed(1.25), 1.25)
        XCTAssertEqual(opening.phase, .ready)
        XCTAssertFalse(opening.showsWaiting(elapsed: 3.1, manual: false))
        XCTAssertEqual(YearInReviewCoverSlideView.phase(for: opening.displayElapsed(3.1), reduceMotion: false), .highlights)
    }

    func testOpening_oneOrTwentyTapsAdvanceOnlyOneSlide() {
        for tapCount in [1, 20] {
            var opening = YearInReviewStoryOpeningState()
            for _ in 0..<tapCount { opening.requestSkip() }
            XCTAssertTrue(opening.wantsSkipGreeting)
            XCTAssertTrue(opening.showsWaiting(elapsed: 0.2, manual: false))
            XCTAssertEqual(opening.receive(slideCount: 16, elapsed: 0.2), .seek(index: 1, elapsed: 0))
            XCTAssertFalse(opening.wantsSkipGreeting)
            XCTAssertNil(opening.receive(slideCount: 16, elapsed: 0.2))
        }
        var coverOnly = YearInReviewStoryOpeningState()
        coverOnly.requestSkip()
        XCTAssertEqual(coverOnly.receive(slideCount: 1, elapsed: 0.2), .seek(index: 0, elapsed: 3.1))
    }

    func testOpening_slowReportHoldsAtHighlightsAndResumesFromBoundary() {
        var opening = YearInReviewStoryOpeningState()
        XCTAssertFalse(opening.showsWaiting(elapsed: 3.1.nextDown, manual: false))
        for elapsed in [3.1, 5, 60] {
            XCTAssertEqual(opening.displayElapsed(elapsed), 3.1)
            XCTAssertTrue(opening.showsWaiting(elapsed: elapsed, manual: false))
        }
        XCTAssertEqual(opening.receive(slideCount: 16, elapsed: 60), .seek(index: 0, elapsed: 3.1))
        XCTAssertEqual(opening.displayElapsed(3.25), 3.25)
        XCTAssertFalse(opening.showsWaiting(elapsed: 3.25, manual: false))
    }

    func testOpening_emptyReportWinsOverPendingSkips() {
        for tapCount in [0, 20] {
            var opening = YearInReviewStoryOpeningState()
            for _ in 0..<tapCount { opening.requestSkip() }
            XCTAssertEqual(opening.receive(slideCount: 0, elapsed: 0.6), .showEmpty)
            XCTAssertEqual(opening.phase, .empty)
            XCTAssertFalse(opening.wantsSkipGreeting)
            XCTAssertFalse(opening.showsWaiting(elapsed: 4, manual: true))
        }
    }

    func testOpening_manualPlaybackWaitsImmediatelyAndNewYearStartsFresh() {
        var opening = YearInReviewStoryOpeningState()
        opening.requestSkip()
        opening = YearInReviewStoryOpeningState()
        XCTAssertFalse(opening.wantsSkipGreeting)
        XCTAssertTrue(opening.showsWaiting(elapsed: 0, manual: true))
        XCTAssertEqual(opening.receive(slideCount: 16, elapsed: 0), .continuePlaying)
        XCTAssertFalse(opening.showsWaiting(elapsed: 0, manual: true))
    }

    @MainActor func testReviewThumbnailCache_boundsCostAndCountAndClearsOnDeletionOrPressure() {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { _ in }
        let size = PhotoThumbnailCache.decodedCost(of: image)
        for cache in [YearInReviewThumbnailCache(countLimit: 2, costLimit: 10 * size),
                      YearInReviewThumbnailCache(countLimit: 10, costLimit: 2 * size)] {
            for key in ["first", "second", "third", "third"] { cache.insert(image, for: key) }
            XCTAssertNil(cache.image(for: "first"))
            XCTAssertTrue(cache.image(for: "third") === image)
            cache.remove("third")
            XCTAssertNil(cache.image(for: "third"))
            cache.clear()
            XCTAssertNil(cache.image(for: "second"))
        }
        let shared = PhotoThumbnailCache()
        shared.setThumbnail(image, for: "memory", usage: .yearInReview)
        shared.setThumbnail(image, for: "deleted", usage: .yearInReview)
        shared.removeImages(for: "deleted")
        XCTAssertNil(shared.thumbnail(for: "deleted", usage: .yearInReview))
        NotificationCenter.default.post(name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
        XCTAssertNil(shared.thumbnail(for: "memory", usage: .yearInReview))
    }

    func testScheduleBarRatio_scalesToTheLargestCategoryAndHandlesEmptyData() {
        XCTAssertEqual(YearInReviewScheduleSlideView.normalizedBarRatio(for: 68, maxCount: 68), 1)
        XCTAssertEqual(YearInReviewScheduleSlideView.normalizedBarRatio(for: 46, maxCount: 68), 0.67647, accuracy: 0.00001)
        XCTAssertEqual(YearInReviewScheduleSlideView.normalizedBarRatio(for: 24, maxCount: 68), 0.35294, accuracy: 0.00001)
        XCTAssertEqual(YearInReviewScheduleSlideView.normalizedBarRatio(for: 0, maxCount: 68), 0)
        XCTAssertEqual(YearInReviewScheduleSlideView.normalizedBarRatio(for: 24, maxCount: 0), 0)
    }

    @MainActor func testPlaybackClock_preservesElapsedAcrossOverlappingPauseReasons() {
        let start = Date(timeIntervalSinceReferenceDate: 100)
        let clock = YearInReviewPlaybackClock()
        clock.setPlaying(true, at: start)
        clock.setPlaying(false, at: start.addingTimeInterval(2))
        clock.setPlaying(false, at: start.addingTimeInterval(8))
        XCTAssertEqual(clock.elapsed(at: start.addingTimeInterval(100)), 2)
        clock.setPlaying(true, at: start.addingTimeInterval(100))
        clock.setPlaying(true, at: start.addingTimeInterval(101))
        XCTAssertEqual(clock.elapsed(at: start.addingTimeInterval(103)), 5)
    }

    @MainActor func testPlaybackClock_discardsStalledTimeAndResumesAtNormalSpeed() {
        let start = Date(timeIntervalSinceReferenceDate: 100)
        let clock = YearInReviewPlaybackClock(maximumFrameStep: 0.25)
        clock.setPlaying(true, at: start)
        let firstFrame = start.addingTimeInterval(5)
        XCTAssertEqual(clock.elapsed(at: firstFrame), 0.25)
        clock.advance(to: firstFrame)
        clock.advance(to: firstFrame)
        clock.advance(to: start)
        let nextFrame = firstFrame.addingTimeInterval(1.0 / 30)
        XCTAssertEqual(clock.elapsed(at: nextFrame), 0.25 + 1.0 / 30, accuracy: 0.00001)
        clock.advance(to: nextFrame)
        let secondHitch = nextFrame.addingTimeInterval(5)
        clock.setPlaying(false, at: secondHitch)
        XCTAssertEqual(clock.elapsed(at: secondHitch), 0.50 + 1.0 / 30, accuracy: 0.00001)
        clock.reset()
        clock.setPlaying(true, at: secondHitch)
        clock.advance(to: nextFrame)
        XCTAssertEqual(clock.elapsed(at: secondHitch.addingTimeInterval(5)), 0.25)
    }

    func testFootprints_revealChronologicallyFromBareMapToFinalSpot() {
        func revealed(_ total: Int, _ elapsed: Double, reduced: Bool = false) -> Int {
            YearInReviewFootprintMapSlideView.revealedPinCount(totalPins: total, elapsed: elapsed, reduceMotion: reduced)
        }
        XCTAssertEqual(revealed(120, 0.549), 0)
        XCTAssertEqual(revealed(120, 0.55), 1)
        XCTAssertEqual(revealed(120, 5.399), 119)
        XCTAssertEqual(revealed(120, 5.4), 120)
        XCTAssertEqual(revealed(120, 0, reduced: true), 120)
        XCTAssertEqual(revealed(1, 0.55), 1)
        XCTAssertEqual(revealed(0, 8), 0)
        let counts = stride(from: 0.0, through: 5.5, by: 0.015).map { revealed(120, $0) }
        XCTAssertEqual(counts.sorted(), counts)
        XCTAssertEqual(Set(counts), Set(0...120))

        let origin = Date(timeIntervalSinceReferenceDate: 0)
        var pins: [YearInReviewFootprintPin] = []
        for index in (0..<1_200).reversed() {
            let date = origin.addingTimeInterval(Double(index / 4) * 86400)
            let pin = YearInReviewFootprintPin(
                id: String(index), name: "Place \(index)", latitude: Double(index) / 100, longitude: 0,
                firstVisitMonth: 1 + index / 100, firstVisitDate: date, visitMonths: [],
                visitCount: index < 3 ? 50 : 1, primaryTagName: nil, primaryTagColorHex: nil
            )
            pins.append(pin)
        }
        let remote = pins[0]
        let farthest = YearInReviewFarthestSpot(name: remote.name, distanceKm: 10, visitDate: remote.firstVisitDate,
                                                latitude: remote.latitude, longitude: remote.longitude)
        let sample = YearInReviewFootprintMapSlideView.displayedPins(from: pins, farthestSpot: farthest)
        XCTAssertEqual(sample.count, 120)
        XCTAssertEqual(sample.map(\.firstVisitDate), sample.map(\.firstVisitDate).sorted())
        XCTAssertTrue(sample.contains(remote))
        XCTAssertTrue(pins.suffix(3).allSatisfy(sample.contains))
    }

    func testFootprintTotals_scaleWithEachRevealedPinAndItsVisitWeight() {
        let pins = [1, 8, 1].enumerated().map { index, visits in
            YearInReviewFootprintPin(id: String(index), name: "Place", latitude: 0, longitude: 0,
                                     firstVisitMonth: 1, firstVisitDate: Date(timeIntervalSinceReferenceDate: Double(index)),
                                     visitMonths: [1], visitCount: visits, primaryTagName: nil, primaryTagColorHex: nil)
        }
        let data = YearInReviewFootprintData(uniqueSpotCount: 12, totalVisitCount: 100, monthlyPins: pins,
                                             monthlyCumulativeCounts: [], farthestSpot: nil, finalMonth: 1)
        let counts = (-1...4).map {
            YearInReviewFootprintMapSlideView.syncedTotals(revealedCount: $0, pins: pins, data: data)
        }
        XCTAssertEqual(counts.map(\.spots), [0, 0, 4, 8, 12, 12])
        XCTAssertEqual(counts.map(\.visits), [0, 0, 10, 90, 100, 100])
        let empty = YearInReviewFootprintMapSlideView.syncedTotals(revealedCount: 1, pins: [], data: data)
        XCTAssertEqual(empty.spots, 0)
        XCTAssertEqual(empty.visits, 0)
    }

    func testPersonalityReveal_toursAllEightThenLocksOnWinnerBeforeExplanation() {
        for winner in YearInReviewPersonalityKind.allCases {
            func state(_ elapsed: Double, reduced: Bool = false) -> YearInReviewPersonalitySlideView.RevealState {
                YearInReviewPersonalitySlideView.revealState(elapsed: elapsed, kind: winner, reduceMotion: reduced)
            }
            XCTAssertEqual(state(0), .preview)
            XCTAssertEqual(state(0.949), .preview)
            var visited = Set<YearInReviewPersonalityKind>()
            for tick in 95..<325 {
                guard case .roulette(let highlighted) = state(Double(tick) / 100) else {
                    return XCTFail("Expected the showcase before lock-on")
                }
                visited.insert(highlighted)
            }
            XCTAssertEqual(visited, Set(YearInReviewPersonalityKind.allCases))
            XCTAssertEqual(state(3.249), .roulette(winner))
            XCTAssertEqual(state(3.25), .locked(winner))
            XCTAssertEqual(state(4.849), .locked(winner))
            XCTAssertEqual(state(4.85), .explanation)
            XCTAssertEqual(state(12), .explanation)
            XCTAssertEqual(state(0, reduced: true), .explanation)
            XCTAssertEqual(state(3.25, reduced: true), .explanation)
        }
    }

    @MainActor func testSplitSlides_fitPortraitAtStandardTextSizeWithAllDetails() {
        // 375 × 812 portrait, after safe areas, story controls and the page padding.
        func assertFits(_ view: some View, line: UInt = #line) {
            let controller = UIHostingController(rootView: view.environment(\.dynamicTypeSize, .large))
            let size = controller.sizeThatFits(in: CGSize(width: 327, height: 10_000))
            XCTAssertLessThanOrEqual(size.height, 635, "Slide height: \(size.height)", line: line)
        }
        let date = Date(timeIntervalSinceReferenceDate: 0)
        let week = YearInReviewBusiestWeek(weekStart: date, weekEnd: date.addingTimeInterval(518_400),
                                           eventCount: 32, scheduledHours: 42, completedTasksCount: 28,
                                           averageSleepHours: 7.5, averageMood: 4, habitCompletionRate: 0.82)
        let categories = (1...5).map {
            YearInReviewCategoryStat(categoryName: "Category \($0)", eventCount: 10, totalHours: 8, shareRatio: 0.2)
        }
        let schedule = YearInReviewScheduleData(totalEvents: 520, allDayEventsCount: 40, totalScheduledHours: 835,
                                               categoryBreakdown: categories, completedTasksCount: 415,
                                               highPriorityCompletedCount: 92, onTimeCompletionRate: 0.93, busiestWeek: week)
        let day = YearInReviewMostWalkedDay(date: date, steps: 23_456, photoPath: "walk.jpg", isVideo: false,
                                            locationNames: (1...20).map { "Riverside Park entrance \($0)" },
                                            diarySnippet: String(repeating: "散歩の記録。", count: 20), mood: .high)
        let steps = YearInReviewStepsData(totalSteps: 3_000_000, recordedDays: 350, averageDailySteps: 8_571,
                                          estimatedDistanceKm: 2_160, distanceComparison: .fullMarathons(count: 51),
                                          mostWalkedDay: day)
        assertFits(YearInReviewScheduleSlideView(data: schedule))
        assertFits(YearInReviewBusiestWeekSlideView(data: week))
        assertFits(YearInReviewStepsSlideView(data: steps))
        assertFits(YearInReviewMostWalkedDaySlideView(data: day, hidesText: false))
    }

    @MainActor func testPlaybackDurations_matchAllSixteenSlides() throws {
        let calendar = Calendar(identifier: .gregorian)
        let day = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 6, day: 8)))
        var input = YearInReviewInput(year: 2026, referenceDate: day, calendar: calendar, locale: Locale(identifier: "en_US"))
        input.localEvents = [CalendarEvent(title: "Meeting", startDate: day, endDate: day.addingTimeInterval(3_600), calendarName: "Work")]
        input.tasks = [Task(title: "Plan", isCompleted: true, completedAt: day)]
        let habit = Habit(title: "Read", iconName: "book", colorHex: "#ffffff", schedule: .daily, createdAt: day)
        input.habits = [habit]
        input.habitRecords = [HabitRecord(habitID: habit.id, date: day, isCompleted: true)]
        let place = DiaryLocation(name: "Park", address: nil, latitude: 35, longitude: 139, mapItemURL: nil)
        input.diaryEntries = [DiaryEntry(date: day, text: "Walk", mood: .high, locations: [place], photoPaths: ["park.jpg"])]
        var health = HealthSummary(date: day)
        health.steps = 300
        health.sleepHours = 7
        input.healthSummaries = [health]
        let slides = YearInReviewAggregator.build(input: input).slides
        XCTAssertEqual(slides.map(YearInReviewStoryView.slideDuration), [9.5, 7.5, 7.5, 7.5, 7.5, 7.5, 7, 9, 8, 8, 8, 8, 12, 8, 8.5, 5])
        XCTAssertEqual(Set(slides.map(\.id)).count, 16)
        for slide in slides {
            let end = YearInReviewStoryView.slideAnimationEnd(for: slide)
            XCTAssertGreaterThan(end, 0, slide.id.rawValue)
            XCTAssertLessThanOrEqual(end, YearInReviewStoryView.slideDuration(for: slide), slide.id.rawValue)
        }
    }

    func testStorySymbols_useNonStarEmblemsThroughoutTheFeature() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appending(path: "lifelog")
        let views = app.appending(path: "Views/YearInReview")
        let files = try XCTUnwrap(FileManager.default.enumerator(at: views, includingPropertiesForKeys: nil))
        var sources = files.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        XCTAssertFalse(sources.isEmpty)
        sources.append(app.appending(path: "Models/YearInReview/YearInReviewPersonality.swift"))
        for url in sources {
            let source = try String(contentsOf: url, encoding: .utf8)
            XCTAssertNil(source.range(of: #""[^"\n]*(?:\bstars?\b|\bsparkles\b)[^"\n]*""#, options: .regularExpression), url.lastPathComponent)
        }
        let settings = try String(contentsOf: app.appending(path: "Views/Settings/SettingsView.swift"), encoding: .utf8)
        XCTAssertTrue(settings.contains(#"Label(YearInReviewL10n.title.text, systemImage: "book.pages.fill")"#))
        XCTAssertEqual(Set(YearInReviewPersonalityKind.allCases.map(\.symbolName)).count, 8)
    }

    @MainActor func testVisitTagEvidence_localizesBuiltInsAndPreservesCustomTags() {
        let family = String(localized: "家族", bundle: .main)
        XCTAssertEqual(BuiltInDisplayName.locationVisitTag("家族"), family)
        XCTAssertTrue(YearInReviewL10n.tagEvidence("家族", count: 3).contains(family))
        XCTAssertTrue(YearInReviewL10n.tagEvidence("MyCustomTag", count: 3).contains("MyCustomTag"))
    }

    @MainActor func testMonth_formatsCivilYearWithJapaneseAndBuddhistCalendarPreferences() throws {
        for identifier in [Calendar.Identifier.japanese, .buddhist] {
            var calendar = Calendar(identifier: identifier)
            calendar.locale = Locale(identifier: identifier == .japanese ? "en_US@calendar=japanese" : "en_US@calendar=buddhist")
            calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Pacific/Kiritimati"))
            XCTAssertEqual(YearInReviewL10n.month(1, year: 2026, includeYear: true, calendar: calendar), "January 2026")
        }
    }

    @MainActor func testStoryTap_advancesCoverAndPreservesLeadingBackZoneOnLaterPages() {
        XCTAssertEqual(YearInReviewStoryView.tapStep(index: 0, x: 0, width: 100), 1)
        XCTAssertEqual(YearInReviewStoryView.tapStep(index: 1, x: 34, width: 100), -1)
        XCTAssertEqual(YearInReviewStoryView.tapStep(index: 1, x: 35, width: 100), 1)
    }

    @MainActor func testHabitSummary_readsAnnualAndScheduledMonthRatesInOrder() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US")
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Pacific/Kiritimati"))
        func day(_ month: Int, _ day: Int, rate: Double?) throws -> YearInReviewGrassDay {
            let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day)))
            return YearInReviewGrassDay(date: date, level: Int(ceil((rate ?? 0) * 4)), completionRatio: rate)
        }
        let days = try [day(1, 1, rate: 1), day(1, 2, rate: 0), day(1, 3, rate: nil),
                        day(2, 1, rate: nil), day(3, 1, rate: 0)]
        let annualRate = 1.0 / 3
        let data = YearInReviewHabitData(totalCompletions: 1, mvpHabit: nil, perfectDaysCount: 1,
                                         overallCompletionRate: annualRate, strongestWeekday: nil, grassDays: days)
        var buddhist = Calendar(identifier: .buddhist)
        buddhist.locale = calendar.locale
        buddhist.timeZone = calendar.timeZone
        let summary = YearInReviewHabitsSlideView.accessibilitySummary(data: data, year: 2026, calendar: buddhist)
        XCTAssertEqual(summary, [YearInReviewL10n.habitRate.text + " " + YearInReviewL10n.percentage(annualRate),
                                 "Jan " + YearInReviewL10n.percentage(0.5),
                                 "Mar " + YearInReviewL10n.percentage(0)].joined(separator: ", "))
    }

    func testSecretFeature_portugueseSettingsLabelMatchesReviewCopy() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "pt-BR", withExtension: "lproj"))
        let portuguese = try XCTUnwrap(Bundle(url: url))
        XCTAssertEqual(portuguese.localizedString(forKey: "ひみつの機能 🤫", value: nil, table: "Localizable"),
                       "Recurso secreto 🤫")
    }

    @MainActor func testPhotoPermission_distinguishesRestrictedAndDeniedAndAllowsAuthorizedAccess() {
        XCTAssertEqual(YearInReviewShareSheet.savePermissionError(for: .restricted), .photoRestricted)
        XCTAssertEqual(YearInReviewShareSheet.savePermissionError(for: .denied), .photoDenied)
        XCTAssertNil(YearInReviewShareSheet.savePermissionError(for: .authorized))
        XCTAssertNil(YearInReviewShareSheet.savePermissionError(for: .limited))
    }

    func testPhotoLibraryPrompt_matchesTheCatalogInEveryInstalledLanguage() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let catalog = try JSONDecoder().decode(Catalog.self, from: Data(contentsOf: root.appending(path: "lifelog/YearInReview.xcstrings")))
        let key = "NSPhotoLibraryAddUsageDescription"
        let entries = try XCTUnwrap(catalog.strings[key])
        for (language, translation) in entries.localizations {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "InfoPlist", withExtension: "strings", subdirectory: nil, localization: language))
            let strings = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String])
            XCTAssertEqual(strings[key], translation.stringUnit.value, language)
        }
    }

    @MainActor func testPoster_filteredShareImageHasStoryResolutionAndIgnoresUnselectedPhoto() throws {
        let personality = YearInReviewPersonality(kind: .explorer, symbolName: "map.fill",
                                                  evidence: [.visitTagTop(name: "private tag", count: 2)])
        let raw = YearInReviewShareSummary(year: 2026, personality: personality, activeDaysCount: 5,
                                           totalEvents: 3, completedTasksCount: 4, totalSteps: 12345,
                                           distanceComparison: .fullMarathons(count: 0.2), diaryDaysCount: 2,
                                           habitCompletionsCount: 3, uniqueSpotsCount: 1,
                                           miniGrassLevels: Array(repeating: 2, count: 12), topPlaceName: "private place",
                                           representativePhotoPath: "local.jpg", representativePhotoIsVideo: false,
                                           topEmotionTags: [], photoCandidates: [])
        let photo = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).image { context in
            UIColor.yellow.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        func render(_ options: YearInReviewShareOptions, photo: UIImage?) throws -> UIImage {
            let card = YearInReviewShareCardView(filteredSummary: raw.applying(options), backgroundPhoto: photo)
            let renderer = ImageRenderer(content: card)
            renderer.scale = 3
            return try XCTUnwrap(renderer.uiImage)
        }
        let safe = try render(YearInReviewShareOptions(), photo: nil)
        XCTAssertEqual(safe.cgImage?.width, 1080)
        XCTAssertEqual(safe.cgImage?.height, 1920)
        let pixels = try XCTUnwrap(safe.pngData())
        XCTAssertEqual(pixels, try render(YearInReviewShareOptions(), photo: photo).pngData())
        var options = YearInReviewShareOptions()
        options.includeRepresentativePhoto = true
        XCTAssertEqual(pixels, try render(options, photo: nil).pngData())
        XCTAssertNotEqual(pixels, try render(options, photo: photo).pngData())
    }

    private func signature(_ format: String) throws -> [String] {
        let pattern = #"%%|%(?:(\d+)\$)?([-+#0 ']*\d*(?:\.\d+)?(?:hh|ll|h|l|z|t|j|L)?[@diuoxXfFeEgGaAcCsSp])"#
        let regex = try NSRegularExpression(pattern: pattern)
        let source = format as NSString
        var implicitIndex = 0
        return regex.matches(in: format, range: NSRange(location: 0, length: source.length)).compactMap { match in
            guard match.range(at: 2).location != NSNotFound else { return nil }
            implicitIndex += 1
            let index = match.range(at: 1).location == NSNotFound ? String(implicitIndex) : source.substring(with: match.range(at: 1))
            return index + ":" + source.substring(with: match.range(at: 2))
        }.sorted()
    }

    @MainActor func testNewLetter_prefillsSuppliedDateAndRetainsTomorrowAtNoonDefault() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 31, hour: 21)))
        let supplied = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 12, day: 1, hour: 9, minute: 15)))
        let prefilled = LetterEditorView.newLetterDelivery(defaultDeliveryDate: supplied, now: now, calendar: calendar)
        XCTAssertEqual(prefilled.date, supplied)
        XCTAssertEqual(prefilled.time, supplied)
        let standard = LetterEditorView.newLetterDelivery(defaultDeliveryDate: nil, now: now, calendar: calendar)
        XCTAssertEqual(standard.date, calendar.date(byAdding: .day, value: 1, to: now))
        XCTAssertEqual(calendar.component(.hour, from: standard.time), 12)
        XCTAssertEqual(calendar.component(.minute, from: standard.time), 0)
    }
}
