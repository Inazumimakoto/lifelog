import SwiftUI

struct YearInReviewBusiestWeekSlideView: View {
    let data: YearInReviewBusiestWeek

    private let interval: String
    private let hoursText: String
    private let tasksText: String
    private let sleepText: String?
    private let moodText: String?
    private let rateText: String?

    init(data: YearInReviewBusiestWeek) {
        self.data = data
        interval = (data.weekStart..<data.weekEnd.addingTimeInterval(1)).formatted(.interval.month(.abbreviated).day())
        hoursText = YearInReviewL10n.duration(minutes: data.scheduledHours * 60)
        tasksText = data.completedTasksCount.formatted()
        sleepText = data.averageSleepHours.map { YearInReviewL10n.duration(minutes: $0 * 60) }
        moodText = data.averageMood.map { YearInReviewL10n.decimal($0) }
        rateText = data.habitCompletionRate.map { YearInReviewL10n.percentage($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ReviewHeading(title: .busyWeek, symbol: "flame.fill")
            Text(verbatim: interval)
                .font(.title2.bold()).fontDesign(.serif)
            ReviewMotionReader { motion in
                ReviewHero(value: YearInReviewL10n.number(motion.count(data.eventCount, from: 0.2, duration: 1.05)), label: .events)
            }
            .reviewBeat(from: 0.2)
            ReviewPanel {
                ReviewMetric(label: .scheduledHours, value: hoursText)
                ReviewMetric(label: .tasks, value: tasksText).reviewBeat(from: 1.85)
                if let sleepText {
                    ReviewMetric(label: .averageSleep, value: sleepText)
                        .reviewBeat(from: 2.2)
                }
                if let moodText {
                    ReviewMetric(label: .averageMood, value: moodText).reviewBeat(from: 2.55)
                }
                if let rateText {
                    ReviewMetric(label: .habitRate, value: rateText).reviewBeat(from: 2.9)
                }
            }
            .reviewBeat(from: 1.5)
        }
    }
}
