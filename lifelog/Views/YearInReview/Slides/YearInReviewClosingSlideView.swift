import SwiftUI

struct YearInReviewClosingSlideView: View {
    nonisolated struct YearRollParts: Equatable {
        let prefix: String
        let oldSuffix: String
        let newSuffix: String
    }

    nonisolated static let rollStart: TimeInterval = 0.75
    nonisolated static let rollDuration: TimeInterval = 0.75

    nonisolated static func yearRollSplit(from year: Int, to nextYear: Int) -> YearRollParts {
        let oldDigits = Array(String(year))
        let newDigits = Array(String(nextYear))
        guard oldDigits.count == newDigits.count else {
            return YearRollParts(prefix: "", oldSuffix: String(year), newSuffix: String(nextYear))
        }
        var shared = 0
        while shared < oldDigits.count, oldDigits[shared] == newDigits[shared] {
            shared += 1
        }
        return YearRollParts(
            prefix: String(oldDigits[..<shared]),
            oldSuffix: String(oldDigits[shared...]),
            newSuffix: String(newDigits[shared...])
        )
    }

    nonisolated static func rollProgress(elapsed: TimeInterval, reduceMotion: Bool) -> Double {
        if reduceMotion { return 1 }
        guard elapsed > rollStart else { return 0 }
        let t = min(1, (elapsed - rollStart) / rollDuration)
        guard t < 1 else { return 1 }
        let peak = 1.06
        let inflection = 0.75
        if t < inflection {
            let u = t / inflection
            return (u * u * (3 - 2 * u)) * peak
        }
        let u = (t - inflection) / (1 - inflection)
        return peak - (peak - 1) * (u * u * (3 - 2 * u))
    }

    private let rollParts: YearRollParts
    private let title: String
    private let wish: String
    let replay: () -> Void
    let close: () -> Void
    @Environment(\.reviewMotion) private var motion
    @ScaledMetric(relativeTo: .largeTitle) private var yearSize: CGFloat = 64

    init(data: YearInReviewClosingData, replay: @escaping () -> Void, close: @escaping () -> Void) {
        rollParts = Self.yearRollSplit(from: data.year, to: data.nextYear)
        title = YearInReviewL10n.closing(data.year)
        wish = YearInReviewL10n.closingWish(data.nextYear)
        self.replay = replay
        self.close = close
    }

    var body: some View {
        VStack(spacing: 22) {
            VStack(spacing: 18) {
                Image(systemName: "book.pages.fill").font(.largeTitle)
                    .accessibilityHidden(true).reviewBeat(from: 0, scale: 0.72)
                rollingYear
                    .reviewBeat(from: 0.15, duration: 0.5)
                Text(verbatim: title).font(.title.bold()).accessibilityAddTraits(.isHeader)
                    .reviewBeat(from: 1.45)
                Text(verbatim: wish).font(.title3).reviewBeat(from: 1.85)
            }
            .multilineTextAlignment(.center).allowsHitTesting(false)
            VStack(spacing: 8) {
                ReviewActionButton(title: YearInReviewL10n.restart.text, symbol: "arrow.counterclockwise", action: replay)
                Button(action: close) {
                    Text(YearInReviewL10n.close.text)
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(.white.opacity(0.16), in: RoundedRectangle(cornerRadius: 16))
                        .overlay { RoundedRectangle(cornerRadius: 16).strokeBorder(.white.opacity(0.32)) }
                        .contentShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("yearInReview.closing.close")
            }
            .reviewBeat(from: 2.45)
        }
    }

    private var rollingYear: some View {
        let roll = Self.rollProgress(elapsed: motion.elapsed, reduceMotion: motion.reduceMotion)
        let clamped = min(1, max(0, roll))
        let oldOpacity = max(0, 1 - clamped * 1.35)
        let newOpacity = min(1, clamped * 1.45)
        let glowPhase = max(0, min(1, (motion.elapsed - (Self.rollStart + 0.35)) / 0.55))
        let settleGlow = motion.reduceMotion ? 0 : sin(.pi * glowPhase)
        let slotPadding: CGFloat = 8
        return HStack(spacing: 0) {
            if !rollParts.prefix.isEmpty {
                Text(verbatim: rollParts.prefix)
                    .padding(.vertical, slotPadding)
            }
            if !rollParts.oldSuffix.isEmpty || !rollParts.newSuffix.isEmpty {
                ZStack {
                    Text(verbatim: rollParts.oldSuffix).hidden()
                    Text(verbatim: rollParts.newSuffix).hidden()
                    Text(verbatim: rollParts.oldSuffix)
                        .opacity(oldOpacity)
                        .visualEffect { content, proxy in
                            content.offset(y: -roll * proxy.size.height * 1.15)
                        }
                    Text(verbatim: rollParts.newSuffix)
                        .shadow(color: .white.opacity(0.5 * settleGlow), radius: 12)
                        .opacity(newOpacity)
                        .visualEffect { content, proxy in
                            content.offset(y: (1 - roll) * proxy.size.height * 1.15)
                        }
                }
                .padding(.vertical, slotPadding)
                .mask {
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: .black, location: 0.07),
                            .init(color: .black, location: 0.93),
                            .init(color: .clear, location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            }
        }
        .font(.system(size: yearSize, weight: .bold, design: .serif).monospacedDigit())
        .lineLimit(1)
        .accessibilityHidden(true)
    }
}
