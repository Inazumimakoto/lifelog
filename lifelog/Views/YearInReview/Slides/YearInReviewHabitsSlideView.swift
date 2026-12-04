import SwiftUI

struct YearInReviewHabitsSlideView: View {
    let data: YearInReviewHabitData

    @Environment(\.reviewMotion) private var motion
    private let summary: String
    private let strongestWeekday: String?
    private let grid: HabitHeatmapGrid
    private let habitColor: Color
    private let habitTotal: String
    private let habitRate: String?

    init(data: YearInReviewHabitData, year: Int) {
        self.data = data
        let calendar = CalendarWeekStart.current.applying(to: YearInReviewPeriod.civilCalendar(from: .current))
        let first = data.grassDays.first?.date
        let offset = first.map { (calendar.component(.weekday, from: $0) - calendar.firstWeekday + 7) % 7 } ?? 0
        let days = first.flatMap { calendar.range(of: .day, in: .year, for: $0)?.count } ?? 365
        grid = HabitHeatmapGrid(days: days, offset: offset, grass: data.grassDays)
        habitColor = data.mvpHabit.flatMap { Color(hex: $0.colorHex) } ?? .mint
        habitTotal = data.mvpHabit?.totalCompletions.formatted() ?? ""
        habitRate = data.mvpHabit?.completionRate.map { YearInReviewL10n.percentage($0) }
        strongestWeekday = data.strongestWeekday.map { day in
            calendar.standaloneWeekdaySymbols[day.weekday.rawValue - 1] + " · " + YearInReviewL10n.percentage(day.completionRate)
        }
        summary = Self.accessibilitySummary(data: data, year: year, calendar: calendar)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ReviewHeading(title: .habits, symbol: "leaf.fill")
            ReviewHero(value: YearInReviewL10n.number(motion.count(data.totalCompletions, from: 0.2, duration: 1.05)), label: .checkIns)
                .reviewBeat(from: 0.2)
            if let habit = data.mvpHabit {
                ReviewPanel {
                    Text(YearInReviewL10n.mvp.text).font(.subheadline.bold())
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.title2).frame(width: 50, height: 50)
                            .background(habitColor.opacity(0.55), in: Circle())
                        Text(verbatim: habit.title).font(.title.bold())
                    }
                    ReviewPill(text: YearInReviewL10n.streak(motion.count(habit.longestStreak, from: 1.5)), symbol: "flame.fill")
                    ReviewMetric(label: .checkIns, value: habitTotal)
                    if let habitRate {
                        ReviewMetric(label: .habitRate, value: habitRate)
                    }
                }
                .reviewBeat(from: 1.5)
            }
            ReviewPanel {
                ReviewMetric(label: .perfectDays, value: YearInReviewL10n.number(motion.count(data.perfectDaysCount, from: 2.65)))
                if let strongestWeekday { ReviewMetric(label: .strongestWeekday, value: strongestWeekday) }
            }
            .reviewBeat(from: 2.65)
            ReviewPanel {
                Text(YearInReviewL10n.grass.text).font(.headline).accessibilityHidden(true)
                heatmap
            }
            .reviewBeat(from: 3.65)
        }
    }

    private var heatmap: some View {
        HabitHeatmap(grid: grid, revealedColumns: motion.count(grid.columns, from: 3.7, duration: 1.8))
            .equatable()
            .aspectRatio(CGFloat(grid.columns) / 7, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(YearInReviewL10n.grass.text)
        .accessibilityValue(summary)
    }

    static func accessibilitySummary(data: YearInReviewHabitData, year: Int, calendar: Calendar = .current) -> String {
        let civil = YearInReviewPeriod.civilCalendar(from: calendar)
        var parts: [String] = []
        if let rate = data.overallCompletionRate {
            parts.append(YearInReviewL10n.habitRate.text + " " + YearInReviewL10n.percentage(rate))
        }
        let months = Dictionary(grouping: data.grassDays) { civil.component(.month, from: $0.date) }
        for (month, days) in months.sorted(by: { $0.key < $1.key }) {
            if let rate = YearInReviewAggregator.average(days.compactMap(\.completionRatio)) {
                let name = YearInReviewL10n.month(month, year: year, calendar: civil)
                parts.append(name + " " + YearInReviewL10n.percentage(rate))
            }
        }
        return parts.joined(separator: ", ")
    }
}

/// Prepared once for this year's layout. Both canvases are static; a mask reveals whole weeks.
private final class HabitHeatmapGrid {
    struct Cell {
        let x: CGFloat
        let y: CGFloat
        let color: Color
    }
    let cells: [Cell]
    let columns: Int
    static let empty = Color.white.opacity(0.035)

    init(days: Int, offset: Int, grass: [YearInReviewGrassDay]) {
        columns = (offset + days + 6) / 7
        let colors = HabitContributionPalette.colors(for: .dark)
        cells = (0..<days).map { day in
            let position = offset + day
            let color = grass.indices.contains(day) ? colors[grass[day].level] : Self.empty
            return Cell(x: CGFloat(position / 7), y: CGFloat(position % 7), color: color)
        }
    }
}

private struct HabitHeatmap: View, Equatable {
    let grid: HabitHeatmapGrid
    let revealedColumns: Int

    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.grid === rhs.grid && lhs.revealedColumns == rhs.revealedColumns
    }

    var body: some View {
        canvas(colored: false)
            .overlay {
                canvas(colored: true).mask {
                    Rectangle().scaleEffect(x: CGFloat(revealedColumns) / CGFloat(grid.columns), anchor: .leading)
                }
            }
    }

    private func canvas(colored: Bool) -> some View {
        Canvas { context, size in
            let pitch = size.width / CGFloat(grid.columns)
            let side = max(1, pitch - 1)
            for cell in grid.cells {
                let rect = CGRect(x: cell.x * pitch, y: cell.y * pitch, width: side, height: side)
                context.fill(Path(roundedRect: rect, cornerRadius: min(1, side / 4)),
                             with: .color(colored ? cell.color : HabitHeatmapGrid.empty))
            }
        }
    }
}
