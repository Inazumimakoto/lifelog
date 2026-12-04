import SwiftUI

struct YearInReviewSelection: Identifiable {
    let year: Int
    var id: Int { year }
}

/// Annual story and its entry points are specified in requirements §4.15.
struct YearInReviewStoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("isDiaryTextHidden") private var isDiaryTextHidden = false
    @AppStorage(CalendarWeekStart.storageKey, store: CalendarWeekStart.defaults)
    private var weekStartRawValue = CalendarWeekStart.sunday.rawValue
    @StateObject private var viewModel: YearInReviewViewModel
    @State private var index = 0
    @State private var opening = YearInReviewStoryOpeningState()
    @State private var waitingAtBoundary = false
    @State private var playbackRun = 0
    @State private var clock = YearInReviewPlaybackClock(maximumFrameStep: 0.25)
    @State private var isUserPaused = false
    @State private var isHoldingToPause = false
    @State private var isModalPresented = false
    @State private var finished = false
    @State private var sheet: Destination?

    private enum Destination: Identifiable {
        case years, catalog(YearInReviewPersonalityKind), share(YearInReviewShareSummary)
        case letter(Date), paywall

        var id: String {
            switch self {
            case .years: "years"
            case .catalog: "catalog"
            case .share: "share"
            case .letter: "letter"
            case .paywall: "paywall"
            }
        }
    }

    init(store: AppDataStore, initialYear: Int) {
        _viewModel = StateObject(wrappedValue: YearInReviewViewModel(store: store, selectedYear: initialYear))
    }

    private struct LoadRequest: Equatable {
        let year: Int
        let hidden: Bool
        let weekStart: CalendarWeekStart
    }

    private var slide: YearInReviewSlide? {
        guard opening.phase == .ready, let slides = viewModel.report?.slides, slides.indices.contains(index) else { return nil }
        return slides[index]
    }

    private var manualPlayback: Bool { reduceMotion || voiceOver }

    private var isPaused: Bool {
        isUserPaused || isHoldingToPause || isModalPresented || scenePhase != .active
            || manualPlayback || finished || opening.phase == .empty || (opening.phase == .loading && waitingAtBoundary)
    }

    var body: some View {
        let request = LoadRequest(year: viewModel.selectedYear, hidden: isDiaryTextHidden,
                                  weekStart: CalendarWeekStart(rawValue: weekStartRawValue) ?? .sunday)
        let current = slide
        let count = opening.phase == .ready ? (viewModel.report?.slides.count ?? 1) : 1
        let duration = current.map(Self.slideDuration) ?? Self.coverDuration
        let animationEnd = current.map(Self.slideAnimationEnd) ?? YearInReviewCoverSlideView.highlightsStart
        let content = page(current)
        let playbackClock = clock
        let manual = manualPlayback
        let paused = isPaused
        let schedule = AnimationTimelineSchedule(minimumInterval: 1.0 / 30, paused: paused)
        VStack(spacing: 0) {
            if opening.phase != .empty {
                seekBar(count: count) {
                    TimelineView(schedule) { tick in
                        let elapsed = opening.displayElapsed(manual || finished ? duration : playbackClock.elapsed(at: tick.date))
                        Rectangle().fill(.white)
                            .scaleEffect(x: min(1, elapsed / duration), anchor: .leading)
                            .onChange(of: tick.date, initial: true) { _, date in playbackClock.advance(to: date) }
                            .onChange(of: elapsed >= animationEnd, initial: true) { _, reached in
                                if reached, opening.phase == .loading, !manual {
                                    clock.reset(elapsed: YearInReviewCoverSlideView.highlightsStart)
                                    waitingAtBoundary = true
                                }
                            }
                            .onChange(of: elapsed >= duration && !paused) { _, reached in
                                guard reached, slide?.id == current?.id, !isPaused else { return }
                                if index + 1 < count { move(to: index + 1) }
                                else { finished = true }
                            }
                    }
                }
            }
            chrome
            if opening.phase == .empty {
                emptyPage
            } else {
                ReviewTimedContent(clock: clock, run: playbackRun, end: animationEnd, interval: 1.0 / 30,
                                   paused: paused, manual: manual) { elapsed in
                    content.environment(\.reviewMotion, YearInReviewMotion(elapsed: elapsed, reduceMotion: manual))
                }
            }
        }
        .background {
            ReviewTimedContent(clock: clock, run: playbackRun, end: animationEnd, interval: 0.5,
                               paused: paused, manual: manual) { elapsed in
                YearInReviewBackdrop(slide: current?.id ?? .cover, elapsed: manual ? 0 : floor(elapsed * 2) / 2)
            }
            .ignoresSafeArea()
        }
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
        .onChange(of: isPaused, initial: true) { _, paused in clock.setPlaying(!paused, at: .now) }
        .task(id: request) {
            resetOpening()
            await viewModel.load(isDiaryTextHidden: request.hidden, weekStart: request.weekStart)
        }
        .onReceive(viewModel.$report) { report in
            guard let report, report.year == viewModel.selectedYear else { return }
            let arrival = opening.receive(slideCount: report.slides.count, elapsed: clock.elapsed(at: .now))
            switch arrival {
            case .seek(let next, let elapsed):
                index = next
                resetClock(startingAt: elapsed)
            case .showEmpty:
                clock.setPlaying(false, at: .now)
            case .continuePlaying, nil:
                break
            }
        }
        .sheet(item: $sheet, onDismiss: { isModalPresented = false }) { destination in
            switch destination {
            case .years: yearMenu
            case .catalog(let kind): YearInReviewPersonalityCatalogSheet(year: viewModel.selectedYear, achieved: kind)
            case .share(let summary): YearInReviewShareSheet(rawSummary: summary, options: $viewModel.shareOptions)
            case .letter(let deliveryDate): NavigationStack { LetterEditorView(defaultDeliveryDate: deliveryDate) }
            case .paywall: PremiumPaywallView()
            }
        }
        .accessibilityAction(.escape) { dismiss() }
    }

    private var emptyPage: some View {
        VStack(spacing: 22) {
            Image(systemName: "book.pages.fill").font(.largeTitle).accessibilityHidden(true)
            Text(YearInReviewL10n.empty(viewModel.selectedYear)).font(.title3).multilineTextAlignment(.center)
        }
        .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func seekBar(count: Int, @ViewBuilder activeSegment: @escaping () -> some View) -> some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { segment in
                Capsule()
                    .fill(.white.opacity(segment < index ? 1 : 0.25))
                    .overlay {
                        if segment == index { activeSegment().clipShape(Capsule()) }
                    }
            }
        }
        .frame(height: 3).padding(.horizontal, 18).padding(.top, 4)
        .accessibilityHidden(true)
    }

    private var chrome: some View {
        HStack {
            Button { present(.years) } label: {
                ReviewPill(text: String(viewModel.selectedYear), symbol: "chevron.down").frame(minHeight: 44).contentShape(Rectangle())
            }.buttonStyle(.plain).accessibilityHint(YearInReviewL10n.chooseYear.text)
            Spacer()
            if opening.phase != .empty {
                if manualPlayback {
                    chromeButton("chevron.left", .previous) { move(to: index - 1) }.disabled(index == 0)
                    chromeButton("chevron.right", .next) { move(to: index + 1) }.disabled(opening.phase == .ready && index + 1 == viewModel.report?.slides.count)
                } else {
                    chromeButton(isUserPaused || finished ? "play.fill" : "pause.fill", isUserPaused || finished ? .resume : .pause) {
                        if finished { restartSlide() } else { isUserPaused.toggle() }
                    }
                }
            }
            chromeButton("xmark", .close) { dismiss() }
        }
        .padding(.horizontal, 18).padding(.top, 5)
    }

    private var yearMenu: some View {
        let current = YearInReviewPeriod.civilCalendar().component(.year, from: Date())
        let years = Set(viewModel.availableYears).union([current, current - 1, viewModel.selectedYear])
        return NavigationStack {
            List(years.sorted(by: >), id: \.self) { year in
                Button {
                    if year != viewModel.selectedYear {
                        resetOpening()
                        viewModel.selectedYear = year
                    }
                    sheet = nil
                } label: {
                    HStack {
                        Text(verbatim: String(year))
                        Spacer()
                        if year == viewModel.selectedYear { Image(systemName: "checkmark") }
                    }
                }
                .accessibilityAddTraits(year == viewModel.selectedYear ? .isSelected : [])
            }
            .navigationTitle(YearInReviewL10n.chooseYear.text)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(YearInReviewL10n.close.text) { sheet = nil } }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func chromeButton(_ symbol: String, _ label: YearInReviewL10n, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.headline).frame(width: 44, height: 44)
                .background(.black.opacity(0.23), in: Circle()).contentShape(Rectangle())
        }
        .buttonStyle(.plain).accessibilityLabel(label.text)
    }

    private func page(_ slide: YearInReviewSlide?) -> some View {
        let content = slideContent(slide)
        let sourceIndex = index
        return GeometryReader { viewport in
            ScrollView {
                content
                    .frame(maxWidth: 600)
                    .padding(.horizontal, 24).padding(.vertical, 20)
                    .frame(maxWidth: .infinity, minHeight: viewport.size.height)
                    .background {
                        YearInReviewGestureSurface(
                            tap: { x, width in
                                if index == sourceIndex { move(to: sourceIndex + Self.tapStep(index: sourceIndex, x: x, width: width)) }
                            },
                            swipe: { step in if index == sourceIndex { move(to: sourceIndex + step) } }, hold: { isHoldingToPause = $0 }
                        ).accessibilityHidden(true)
                    }
            }
            .scrollBounceBehavior(.basedOnSize)
            .accessibilityAction(named: Text(YearInReviewL10n.previous.text)) { move(to: index - 1) }
            .accessibilityAction(named: Text(YearInReviewL10n.next.text)) { move(to: index + 1) }
            .id(slide?.id ?? .cover)
        }
    }

    @ViewBuilder private func slideContent(_ slide: YearInReviewSlide?) -> some View {
        switch slide {
        case .none, .cover:
            YearInReviewCoverSlideView(year: viewModel.selectedYear, data: slide?.coverData, opening: opening)
                .allowsHitTesting(false)
        case .scheduleAndTasks(let data): YearInReviewScheduleSlideView(data: data).allowsHitTesting(false)
        case .busiestWeek(let data): YearInReviewBusiestWeekSlideView(data: data).allowsHitTesting(false)
        case .habits(let data): YearInReviewHabitsSlideView(data: data, year: viewModel.selectedYear).allowsHitTesting(false)
        case .diaryAndEmotions(let data): YearInReviewDiarySlideView(data: data).allowsHitTesting(false)
        case .moodWave(let data): YearInReviewMoodSlideView(data: data, year: viewModel.selectedYear)
        case .photoFilmRoll(let data): YearInReviewFilmRollSlideView(data: data, year: viewModel.selectedYear).allowsHitTesting(false)
        case .footprintMap(let data): YearInReviewFootprintMapSlideView(data: data, year: viewModel.selectedYear, replay: restartSlide)
        case .homePlaces(let data): YearInReviewHomePlacesSlideView(data: data).allowsHitTesting(false)
        case .stepsHighlight(let data): YearInReviewStepsSlideView(data: data).allowsHitTesting(false)
        case .mostWalkedDay(let data): YearInReviewMostWalkedDaySlideView(data: data, hidesText: isDiaryTextHidden)
        case .sleepAndFitness(let data): YearInReviewSleepFitnessSlideView(data: data).allowsHitTesting(false)
        case .personality(let data): YearInReviewPersonalitySlideView(data: data) { present(.catalog(data.kind)) }
        case .shareCard(let summary): YearInReviewShareCardSlideView(summary: summary, options: viewModel.shareOptions) { present(.share(summary)) }
        case .letterPrompt(let data):
            YearInReviewLetterPromptSlideView(data: data) {
                present(MonetizationService.shared.canUseLetters ? .letter(data.letterDeliveryDate) : .paywall)
            }
        case .closing(let data):
            YearInReviewClosingSlideView(data: data, replay: { isUserPaused = false; move(to: 0) }, close: { dismiss() })
        }
    }

    private nonisolated static let coverDuration: TimeInterval = 9.5

    nonisolated static func slideDuration(for slide: YearInReviewSlide) -> TimeInterval {
        switch slide {
        case .cover: coverDuration
        case .letterPrompt: 8.5
        case .scheduleAndTasks, .busiestWeek, .habits, .diaryAndEmotions, .moodWave: 7.5
        case .photoFilmRoll: 7
        case .homePlaces: 8
        case .footprintMap: 9
        case .stepsHighlight, .mostWalkedDay, .sleepAndFitness, .shareCard: 8
        case .personality: 12
        case .closing: 5
        }
    }

    /// Last visible beat, including optional rows, counters and the final map-pin pulse.
    nonisolated static func slideAnimationEnd(for slide: YearInReviewSlide) -> TimeInterval {
        switch slide {
        case .cover(let data):
            YearInReviewCoverSlideView.capstoneDelay(count: data.highlights.count) + 0.9
        case .scheduleAndTasks(let data):
            data.categoryBreakdown.isEmpty ? 2.05 : min(slideDuration(for: slide), 2.65 + Double(data.categoryBreakdown.count - 1) * 0.48 + 0.62)
        case .busiestWeek(let week):
            if week.habitCompletionRate != nil { 2.9 + 0.55 }
            else if week.averageMood != nil { 2.55 + 0.55 }
            else if week.averageSleepHours != nil { 2.2 + 0.55 }
            else { 1.85 + 0.55 }
        case .habits: 3.7 + 1.8
        case .diaryAndEmotions(let data):
            data.topEmotionTags.isEmpty ? 2.65 + 0.9 : 3.95 + Double(min(3, data.topEmotionTags.count) - 1) * 0.35 + 0.9
        case .moodWave(let data): (data.brightestDay == nil ? 3.25 : 3.9) + 0.55
        case .photoFilmRoll(let data):
            max(2.5, 2.65 + Double((data.months.map(\.month).max() ?? 0) - 1) * 0.14) + 0.55
        case .footprintMap(let data):
            max(0.25 + 0.55, YearInReviewFootprintMapSlideView.pinAnimationEnd(count: data.monthlyPins.count),
                data.farthestSpot == nil ? 0 : 5.6 + 0.9)
        case .homePlaces(let data):
            if !data.topVisitTags.isEmpty { 4.2 + Double(min(5, data.topVisitTags.count) - 1) * 0.22 + 0.9 }
            else if data.topPlaces.count > 1 { 2.15 + Double(min(3, data.topPlaces.count) - 2) * 0.9 + 0.75 }
            else if data.topPlaces.count == 1 { 1.5 + 0.65 }
            else { 0.55 }
        case .stepsHighlight: 3.55 + 0.55
        case .mostWalkedDay(let day): (day.diarySnippet == nil ? 1.75 : 2.6) + 0.55
        case .sleepAndFitness(let data): YearInReviewSleepFitnessSlideView.animationEnd(for: data)
        case .personality: 8.2 + 0.55
        case .shareCard: 1.8 + 0.55
        case .letterPrompt: 2.85 + 0.55
        case .closing: 2.45 + 0.55
        }
    }

    nonisolated static func tapStep(index: Int, x: CGFloat, width: CGFloat) -> Int {
        (index == 0 || x >= width * 0.35) ? 1 : -1
    }

    private func present(_ destination: Destination) {
        isModalPresented = true
        sheet = destination
    }

    private func resetOpening() {
        opening = YearInReviewStoryOpeningState()
        index = 0
        isUserPaused = false
        resetClock()
    }

    private func restartSlide() {
        isUserPaused = false
        resetClock()
    }

    private func resetClock(startingAt elapsed: TimeInterval = 0) {
        finished = false
        playbackRun += 1
        waitingAtBoundary = false
        isHoldingToPause = false
        clock.reset(elapsed: elapsed)
        clock.setPlaying(!isPaused, at: .now)
    }

    private func move(to next: Int) {
        if opening.phase == .loading {
            if next > index { opening.requestSkip() }
            return
        }
        guard let slides = viewModel.report?.slides, slides.indices.contains(next), next != index else { return }
        switch slides[next].id {
        case .busiestWeek, .mostWalkedDay, .shareCard, .letterPrompt, .closing:
            HapticManager.medium()
        default:
            HapticManager.light()
        }
        index = next
        // A reader paging manually while paused should see the new page in full.
        resetClock(startingAt: isUserPaused ? Self.slideDuration(for: slides[next]) : 0)
    }
}

private extension YearInReviewSlide {
    var coverData: YearInReviewCoverData? {
        if case .cover(let data) = self { return data }
        return nil
    }
}
