import Charts
import SwiftUI

struct YearInReviewMoodSlideView: View {
    let data: YearInReviewMoodData
    private let chart: MonthlyChartData
    private let conditionLabel: String?
    private let memory: ReviewDayMemory?
    private let conditionScore: String?

    @Environment(\.reviewMotion) private var motion

    init(data: YearInReviewMoodData, year: Int) {
        self.data = data
        let calendar = Calendar.current
        chart = MonthlyChartData(months: data.monthlyAverages, year: year, calendar: calendar)
        conditionLabel = data.overallAverageCondition.map { YearInReviewL10n.averageCondition.text + " · " + YearInReviewL10n.decimal($0) }
        memory = data.brightestDay.map { ReviewDayMemory(date: $0.date, mood: $0.mood, locations: $0.locationNames,
                                                        mediaPath: $0.photoPath, isVideo: $0.isVideo, photoHeight: 96) }
        conditionScore = data.brightestDay?.conditionScore?.formatted()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ReviewHeading(title: .moodStory, symbol: "waveform.path.ecg").allowsHitTesting(false)
            if let average = data.overallAverageMood ?? data.overallAverageCondition {
                ReviewHero(value: YearInReviewL10n.decimal(motion.value(average, from: 0.2, duration: 1.05)),
                           label: data.overallAverageMood != nil ? .averageMood : .averageCondition)
                    .reviewBeat(from: 0.2).allowsHitTesting(false)
            }
            ReviewPanel {
                MonthlyChart(data: chart, visibleMonthCount: motion.count(12, from: 1.5, duration: 1.75))
                    .equatable().frame(height: 120)
                HStack {
                    if data.overallAverageMood != nil {
                        Label(YearInReviewL10n.mood.text, systemImage: "circle.fill").foregroundStyle(.mint)
                    }
                    if let conditionLabel {
                        Label(conditionLabel,
                              systemImage: "diamond.fill").foregroundStyle(.yellow)
                    }
                }
                .font(.subheadline).reviewBeat(from: 3.25)
            }
            .reviewBeat(from: 1.5).allowsHitTesting(false)
            if let memory {
                ReviewPanel {
                    Text(YearInReviewL10n.brightest.text).font(.headline).allowsHitTesting(false)
                    memory
                    if let conditionScore {
                        ReviewMetric(label: .condition, value: conditionScore).allowsHitTesting(false)
                    }
                }
                .reviewBeat(from: 3.9)
            }
        }
    }
}

private final class MonthlyChartData {
    struct Point: Identifiable {
        let month: Int
        let value: Double
        let segment: String
        let accessibilityLabel: String
        let accessibilityValue: String
        var id: Int { month }
    }

    let monthNames: [Int: String]
    let mood: [Point]
    let condition: [Point]

    init(months: [YearInReviewMonthlyMood], year: Int, calendar: Calendar) {
        let names = Dictionary(uniqueKeysWithValues: (1...12).map { ($0, YearInReviewL10n.month($0, year: year, calendar: calendar)) })
        monthNames = names
        func points(_ key: KeyPath<YearInReviewMonthlyMood, Double?>, label: YearInReviewL10n) -> [Point] {
            var gap = 0
            return months.compactMap { month in
                guard let value = month[keyPath: key] else {
                    gap = month.month
                    return nil
                }
                return Point(month: month.month, value: value, segment: label.rawValue + String(gap),
                             accessibilityLabel: (names[month.month] ?? String(month.month)) + " · " + label.text,
                             accessibilityValue: YearInReviewL10n.decimal(value))
            }
        }
        mood = points(\.averageMood, label: .mood)
        condition = points(\.averageCondition, label: .condition)
    }
}

private struct MonthlyChart: View, Equatable {
    let data: MonthlyChartData
    let visibleMonthCount: Int

    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.data === rhs.data && lhs.visibleMonthCount == rhs.visibleMonthCount
    }

    var body: some View {
        Chart {
            series(data.mood, label: .mood, color: .mint, symbol: .circle)
            series(data.condition, label: .condition, color: .yellow, symbol: .diamond)
        }
        .chartYScale(domain: 1...5).chartXScale(domain: 1...12)
        .chartYAxis { AxisMarks(values: [1, 3, 5]) }
        .chartXAxis {
            AxisMarks(values: [1, 4, 7, 10, 12]) { value in
                AxisValueLabel {
                    if let month = value.as(Int.self), let name = data.monthNames[month] { Text(verbatim: name) }
                }
            }
        }
    }

    @ChartContentBuilder private func series(_ points: [MonthlyChartData.Point], label: YearInReviewL10n,
                                             color: Color, symbol: BasicChartSymbolShape) -> some ChartContent {
        ForEach(points.prefix { $0.month <= visibleMonthCount }) { point in
            LineMark(x: .value(YearInReviewL10n.monthAxis.text, point.month),
                     y: .value(label.text, point.value), series: .value(label.text, point.segment))
                .interpolationMethod(.monotone).foregroundStyle(color)
            PointMark(x: .value(YearInReviewL10n.monthAxis.text, point.month), y: .value(label.text, point.value))
                .symbol(symbol).symbolSize(35).foregroundStyle(color)
                .accessibilityLabel(point.accessibilityLabel)
                .accessibilityValue(point.accessibilityValue)
        }
    }
}
