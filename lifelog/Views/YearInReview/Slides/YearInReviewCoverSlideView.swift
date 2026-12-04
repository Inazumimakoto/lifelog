import SwiftUI

struct YearInReviewCoverSlideView: View {
    let year: Int
    let opening: YearInReviewStoryOpeningState
    private let rows: [HighlightRow]
    private let activeDays: Int?
    private struct HighlightRow: Identifiable {
        let item: YearInReviewCoverHighlight
        let label: String
        let symbol: String
        let tint: Color
        let delay: Double
        let duration: Double
        var id: String { item.id }
    }
    @Environment(\.reviewMotion) private var motion
    private let greetingText: String

    nonisolated enum CoverPhase: Equatable {
        case greeting
        case highlights
    }

    nonisolated struct YearEntranceState: Equatable {
        let angle: Double
        let scale: CGFloat
        let opacity: Double
    }

    nonisolated static let yearEntranceDuration: TimeInterval = 1.0
    nonisolated static let highlightsStart: TimeInterval = 3.1
    nonisolated static let transitionDuration: TimeInterval = 0.6

    nonisolated static func phase(for elapsed: TimeInterval, reduceMotion: Bool) -> CoverPhase {
        (reduceMotion || elapsed >= highlightsStart) ? .highlights : .greeting
    }

    nonisolated static func yearEntrance(elapsed: TimeInterval, reduceMotion: Bool) -> YearEntranceState {
        if reduceMotion || elapsed >= yearEntranceDuration {
            return YearEntranceState(angle: 0, scale: 1, opacity: 1)
        }
        guard elapsed > 0 else {
            return YearEntranceState(angle: -360, scale: 0.55, opacity: 0)
        }
        let t = min(1, elapsed / yearEntranceDuration)
        let spin = 1 - pow(1 - t, 2) * cos(0.85 * .pi * t)
        let angle = -360 * (1 - spin)
        let scaleProgress = YearInReviewMotion.progress(elapsed: elapsed, delay: 0, duration: 0.75, reduceMotion: false)
        let scale = CGFloat(0.55 + 0.45 * scaleProgress + 0.04 * sin(.pi * scaleProgress))
        let opacity = min(1, elapsed / 0.22)
        return YearEntranceState(angle: angle, scale: scale, opacity: opacity)
    }

    nonisolated static func transitionProgress(elapsed: TimeInterval, hasHighlights: Bool, reduceMotion: Bool) -> Double {
        if reduceMotion { return hasHighlights ? 1 : 0 }
        guard hasHighlights, elapsed > highlightsStart else { return 0 }
        let t = min(1, (elapsed - highlightsStart) / transitionDuration)
        return t * t * (3 - 2 * t)
    }

    init(year: Int, data: YearInReviewCoverData?, opening: YearInReviewStoryOpeningState) {
        self.year = year
        self.opening = opening
        greetingText = YearInReviewL10n.coverGreeting(year)
        activeDays = data?.activeDaysCount
        rows = (data?.highlights ?? []).enumerated().map { index, item in
            let style = Self.appearance(for: item)
            return HighlightRow(item: item, label: style.label.text, symbol: style.symbol, tint: style.tint,
                                delay: index == 0 ? 3.45 : 4.55 + Double(index - 1) * 0.36,
                                duration: index == 0 ? 0.90 : 0.45)
        }
    }

    nonisolated static func capstoneDelay(count: Int) -> TimeInterval {
        count == 0 ? 3.45 : 4.65 + Double(count - 1) * 0.36
    }

    var body: some View {
        Group {
            if motion.reduceMotion {
                VStack(spacing: 14) {
                    header
                    greeting
                    if let activeDays { highlights(activeDays: activeDays) }
                }
            } else {
                let showHighlights = activeDays != nil && Self.phase(for: motion.elapsed, reduceMotion: false) == .highlights
                let progress = Self.transitionProgress(elapsed: motion.elapsed, hasHighlights: activeDays != nil, reduceMotion: false)
                let exit = showHighlights ? motion.value(1, from: Self.highlightsStart, duration: 0.32) : 0
                CoverTransitionLayout(progress: CGFloat(progress), spacing: 14) {
                    header
                    greeting
                        .opacity(1 - exit).offset(y: -14 * exit)
                        .accessibilityHidden(showHighlights)
                    if let activeDays {
                        highlights(activeDays: activeDays)
                            .opacity(showHighlights ? 1 : 0)
                            .accessibilityHidden(!showHighlights)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var header: some View {
        let entrance = Self.yearEntrance(elapsed: motion.elapsed, reduceMotion: motion.reduceMotion)
        return VStack(spacing: 14) {
            Image(systemName: "book.pages.fill")
                .font(.title2).padding(10)
                .background(.white.opacity(0.14), in: Circle())
                .accessibilityHidden(true)
                .reviewBeat(from: 0, duration: 0.55, offsetY: 16, scale: 0.72)
            Text(verbatim: String(year))
                .font(.system(size: 110, weight: .black, design: .serif))
                .tracking(-6).lineLimit(1).minimumScaleFactor(0.48)
                .shadow(color: .purple.opacity(0.7), radius: 0, x: 2, y: 4)
                .scaleEffect(entrance.scale)
                .rotation3DEffect(.degrees(entrance.angle), axis: (x: 0, y: 1, z: 0), perspective: 0.45)
                .opacity(entrance.opacity)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var greeting: some View {
        let waiting = opening.showsWaiting(elapsed: motion.elapsed, manual: motion.reduceMotion)
        return VStack(spacing: 12) {
            Text(verbatim: greetingText)
                .font(.title2.bold()).fontDesign(.serif)
                .reviewBeat(from: 0.65)

            Text(YearInReviewL10n.coverSubgreeting.text)
                .font(.body).foregroundStyle(.white.opacity(0.85))
                .reviewBeat(from: 1.45)
            if motion.reduceMotion {
                if waiting {
                    waitingIndicator
                }
            } else {
                ZStack {
                    Text(YearInReviewL10n.loading.text).font(.footnote).hidden()
                        .frame(minHeight: 20)
                    if waiting {
                        waitingIndicator
                            .transition(.opacity)
                    }
                }
            }
        }
        .animation(motion.reduceMotion ? nil : .easeInOut(duration: 0.2), value: waiting)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var waitingIndicator: some View {
        HStack(spacing: 8) {
            ProgressView().tint(.white)
            Text(YearInReviewL10n.loading.text).font(.footnote).foregroundStyle(.white.opacity(0.75))
        }
    }

    private func highlights(activeDays: Int) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 6) {
                ForEach(rows) { row in
                    HStack(spacing: 12) {
                        Image(systemName: row.symbol).foregroundStyle(row.tint)
                            .frame(width: 27).accessibilityHidden(true)
                        Text(verbatim: row.label).font(.headline)
                        Spacer(minLength: 4)
                        Text(verbatim: YearInReviewL10n.coverCount(row.item, count: motion.count(row.item.count, from: row.delay, duration: row.duration)))
                            .font(.title3.bold().monospacedDigit()).fontDesign(.rounded)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(row.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))
                    .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(row.tint.opacity(0.32)) }
                    .accessibilityElement(children: .combine)
                    .reviewBeat(from: row.delay, duration: row.duration, offsetY: 24, scale: 0.93)
                }
            }

            let capstone = Self.capstoneDelay(count: rows.count)
            ReviewPill(text: YearInReviewL10n.activeDaysStacked(motion.count(activeDays, from: capstone)),
                       symbol: "square.3.layers.3d", color: .yellow)
                .reviewBeat(from: capstone, offsetY: 20, scale: 0.88)
        }
    }

    private static func appearance(for highlight: YearInReviewCoverHighlight) -> (label: YearInReviewL10n, symbol: String, tint: Color) {
        switch highlight {
        case .events: (.events, "calendar.badge.checkmark", .cyan)
        case .tasks: (.tasks, "checkmark.circle.fill", .mint)
        case .habits: (.checkIns, "flame.fill", .orange)
        case .diaryDays: (.diaryDays, "book.closed.fill", .pink)
        case .photos: (.media, "photo.on.rectangle.angled", .teal)
        case .spots: (.spots, "mappin.and.ellipse", .yellow)
        case .steps: (.steps, "figure.walk", .green)
        }
    }
}

/// Interpolates the cover's layout height smoothly from greeting to highlights so the header glides instead of jumping.
private struct CoverTransitionLayout: Layout {
    let progress: CGFloat
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let childProposal = ProposedViewSize(width: proposal.width, height: nil)
        let headerSize = subviews[0].sizeThatFits(childProposal)
        let greetingSize = subviews.count > 1 ? subviews[1].sizeThatFits(childProposal) : .zero
        let highlightsSize = subviews.count > 2 ? subviews[2].sizeThatFits(childProposal) : greetingSize
        let greetingHeight = headerSize.height + (subviews.count > 1 ? spacing + greetingSize.height : 0)
        let highlightsHeight = headerSize.height + (subviews.count > 2 ? spacing + highlightsSize.height : (subviews.count > 1 ? spacing + greetingSize.height : 0))
        let height = greetingHeight + (highlightsHeight - greetingHeight) * progress
        let width = proposal.width ?? max(headerSize.width, max(greetingSize.width, highlightsSize.width))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let childProposal = ProposedViewSize(width: bounds.width, height: nil)
        let headerSize = subviews[0].sizeThatFits(childProposal)
        subviews[0].place(at: CGPoint(x: bounds.midX, y: bounds.minY), anchor: .top, proposal: childProposal)
        let bodyY = bounds.minY + headerSize.height + spacing
        if subviews.count > 1 {
            subviews[1].place(at: CGPoint(x: bounds.midX, y: bodyY), anchor: .top, proposal: childProposal)
        }
        if subviews.count > 2 {
            subviews[2].place(at: CGPoint(x: bounds.midX, y: bodyY), anchor: .top, proposal: childProposal)
        }
    }
}
