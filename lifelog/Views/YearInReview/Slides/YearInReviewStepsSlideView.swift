import SwiftUI

struct YearInReviewStepsSlideView: View {
    let data: YearInReviewStepsData

    private let comparison: String
    private let dailySteps: String
    private let recordedDays: String

    init(data: YearInReviewStepsData) {
        self.data = data
        comparison = YearInReviewL10n.comparison(data.distanceComparison)
        dailySteps = data.averageDailySteps.formatted()
        recordedDays = data.recordedDays.formatted()
    }

    @Environment(\.reviewMotion) private var motion

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ReviewHeading(title: .steps, symbol: "figure.walk.motion")
            ReviewHero(value: YearInReviewL10n.number(motion.count(data.totalSteps, from: 0.2, duration: 1.45)), label: .steps)
                .reviewBeat(from: 0.2)
            ReviewPanel {
                ReviewMetric(label: .distance, value: YearInReviewL10n.distance(km: motion.value(data.estimatedDistanceKm, from: 1.85, duration: 1.1)))
                Divider()
                Label(comparison, systemImage: "point.topleft.down.to.point.bottomright.curvepath")
                    .font(.headline)
                    .reviewBeat(from: 2.7)
            }
            .reviewBeat(from: 1.85)
            ReviewPanel {
                ReviewMetric(label: .dailySteps, value: dailySteps)
                ReviewMetric(label: .recordedDays, value: recordedDays)
            }
            .reviewBeat(from: 3.55)
        }
    }
}
