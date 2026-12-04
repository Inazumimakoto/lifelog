import Foundation

/// The cover owns the first 3.1 seconds even when the year's report is still being assembled.
nonisolated struct YearInReviewStoryOpeningState: Equatable {
    enum Phase { case loading, ready, empty }
    enum Arrival: Equatable {
        case continuePlaying
        case seek(index: Int, elapsed: TimeInterval)
        case showEmpty
    }

    private(set) var phase = Phase.loading
    private(set) var wantsSkipGreeting = false

    mutating func requestSkip() {
        if phase == .loading { wantsSkipGreeting = true }
    }

    func displayElapsed(_ elapsed: TimeInterval) -> TimeInterval {
        phase == .loading ? min(elapsed, YearInReviewCoverSlideView.highlightsStart) : elapsed
    }

    func showsWaiting(elapsed: TimeInterval, manual: Bool) -> Bool {
        phase == .loading && (manual || wantsSkipGreeting || elapsed >= YearInReviewCoverSlideView.highlightsStart)
    }

    mutating func receive(slideCount: Int, elapsed: TimeInterval) -> Arrival? {
        guard phase == .loading else { return nil }
        defer { wantsSkipGreeting = false }
        guard slideCount > 0 else {
            phase = .empty
            return .showEmpty
        }
        phase = .ready
        if wantsSkipGreeting && slideCount > 1 { return .seek(index: 1, elapsed: 0) }
        let boundary = YearInReviewCoverSlideView.highlightsStart
        if wantsSkipGreeting || elapsed >= boundary { return .seek(index: 0, elapsed: boundary) }
        return .continuePlaying
    }
}
