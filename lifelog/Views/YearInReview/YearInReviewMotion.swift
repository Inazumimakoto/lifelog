import SwiftUI

/// All story motion is sampled from the same slide clock (requirements §4.15).
nonisolated struct YearInReviewMotion: Equatable {
    let elapsed: TimeInterval
    let reduceMotion: Bool

    static func progress(elapsed: TimeInterval, delay: TimeInterval, duration: TimeInterval, reduceMotion: Bool) -> Double {
        if reduceMotion { return 1 }
        guard elapsed >= delay else { return 0 }
        guard duration > 0 else { return 1 }
        let remaining = 1 - min(1, (elapsed - delay) / duration)
        return 1 - remaining * remaining * remaining
    }

    private static let largeNumberThreshold = 1_000

    static func easeInOutProgress(elapsed: TimeInterval, delay: TimeInterval, duration: TimeInterval, reduceMotion: Bool) -> Double {
        if reduceMotion { return 1 }
        guard elapsed >= delay else { return 0 }
        guard duration > 0 else { return 1 }
        let t = min(1, (elapsed - delay) / duration)
        if t < 0.5 {
            return 8 * t * t * t * t
        }
        let remaining = 1 - t
        return 1 - 8 * remaining * remaining * remaining * remaining
    }

    static func animatedInt(_ target: Int, elapsed: TimeInterval, delay: TimeInterval,
                            duration: TimeInterval = 0.9, reduceMotion: Bool) -> Int {
        let isLarge = target >= largeNumberThreshold || target <= -largeNumberThreshold
        let fraction = isLarge
            ? easeInOutProgress(elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
            : progress(elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
        guard fraction < 1 else { return target }
        return Int(exactly: (Double(target) * fraction).rounded()) ?? target
    }

    static func animatedDouble(_ target: Double, elapsed: TimeInterval, delay: TimeInterval,
                               duration: TimeInterval = 0.9, reduceMotion: Bool) -> Double {
        let isLarge = abs(target) >= Double(largeNumberThreshold)
        let fraction = isLarge
            ? easeInOutProgress(elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
            : progress(elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
        return target * fraction
    }

    func count(_ target: Int, from delay: TimeInterval, duration: TimeInterval = 0.9) -> Int {
        Self.animatedInt(target, elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
    }

    func value(_ target: Double, from delay: TimeInterval, duration: TimeInterval = 0.9) -> Double {
        Self.animatedDouble(target, elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
    }
}

extension EnvironmentValues {
    @Entry var reviewMotion = YearInReviewMotion(elapsed: 0, reduceMotion: true)
}

/// Subscribe only the animated part of a slide to frame updates.
struct ReviewMotionReader<Content: View>: View {
    @Environment(\.reviewMotion) private var motion
    @ViewBuilder let content: (YearInReviewMotion) -> Content

    var body: some View { content(motion) }
}

extension View {
    func reviewBeat(elapsed: TimeInterval, delay: TimeInterval, duration: TimeInterval = 0.55,
                    offsetY: CGFloat = 18, scale: CGFloat = 0.96, reduceMotion: Bool) -> some View {
        let progress = YearInReviewMotion.progress(elapsed: elapsed, delay: delay, duration: duration, reduceMotion: reduceMotion)
        let pop = progress + sin(.pi * progress)
        return opacity(progress)
            .scaleEffect(scale + (1 - scale) * pop)
            .offset(y: offsetY * (1 - progress))
            .allowsHitTesting(progress > 0)
            .accessibilityHidden(progress == 0)
    }

    func reviewBeat(from delay: TimeInterval, duration: TimeInterval = 0.55,
                    offsetY: CGFloat = 18, scale: CGFloat = 0.96) -> some View {
        modifier(ReviewBeat(delay: delay, duration: duration, offsetY: offsetY, scale: scale))
    }
}

private struct ReviewBeat: ViewModifier {
    @Environment(\.reviewMotion) var motion
    let delay: TimeInterval
    let duration: TimeInterval
    let offsetY: CGFloat
    let scale: CGFloat

    func body(content: Content) -> some View {
        content.reviewBeat(elapsed: motion.elapsed, delay: delay, duration: duration,
                           offsetY: offsetY, scale: scale, reduceMotion: motion.reduceMotion)
    }
}

struct YearInReviewAnimatedBar: View {
    @Environment(\.reviewMotion) private var motion
    let targetRatio: Double
    let delay: TimeInterval
    var duration: TimeInterval = 0.9
    let color: Color

    var body: some View {
        let fill = motion.value(min(1, max(0, targetRatio)), from: delay, duration: duration)
        ZStack(alignment: .leading) {
            Capsule().fill(.white.opacity(0.15))
            Capsule().fill(color)
                .scaleEffect(x: max(0.0001, fill), y: 1, anchor: .leading)
                .opacity(fill > 0 ? 1 : 0)
        }
        .frame(height: 6)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }
}

/// Checkpoints displayed frames without invalidating the page that owns the timeline.
@MainActor final class YearInReviewPlaybackClock {
    private let maximumFrameStep: TimeInterval
    private var elapsedTime: TimeInterval = 0
    private var frameDate: Date?

    init(maximumFrameStep: TimeInterval = .infinity) {
        self.maximumFrameStep = maximumFrameStep
    }

    nonisolated deinit {}

    func reset(elapsed: TimeInterval = 0) {
        elapsedTime = elapsed
        frameDate = nil
    }

    func elapsed(at date: Date) -> TimeInterval {
        guard let frameDate else { return elapsedTime }
        return elapsedTime + min(maximumFrameStep, max(0, date.timeIntervalSince(frameDate)))
    }

    func advance(to date: Date) {
        guard let frameDate, date > frameDate else { return }
        elapsedTime = elapsed(at: date)
        self.frameDate = date
    }

    func setPlaying(_ playing: Bool, at date: Date) {
        if playing, frameDate == nil {
            frameDate = date
        } else if !playing, frameDate != nil {
            advance(to: date)
            frameDate = nil
        }
    }
}

/// Settle this subtree locally so finishing a beat cannot recreate the slide's prepared data.
struct ReviewTimedContent<Content: View>: View {
    let clock: YearInReviewPlaybackClock
    let run: Int
    let end: TimeInterval
    let interval: TimeInterval
    let paused: Bool
    let manual: Bool
    @ViewBuilder let content: (TimeInterval) -> Content
    @State private var settledRun: Int?

    var body: some View {
        let settled = settledRun == run
        TimelineView(.animation(minimumInterval: interval, paused: paused || manual || settled)) { tick in
            let elapsed = manual || settled ? end : min(clock.elapsed(at: tick.date), end)
            content(elapsed)
                .onChange(of: elapsed >= end, initial: true) { _, reached in
                    if reached && !manual { settledRun = run }
                }
        }
    }
}
