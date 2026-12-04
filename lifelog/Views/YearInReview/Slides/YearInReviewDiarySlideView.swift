import SwiftUI

struct YearInReviewDiarySlideView: View {
    let data: YearInReviewDiaryData

    @Environment(\.reviewMotion) private var motion
    private let streak: String
    private let tags: [(id: UUID, rank: String, name: String, count: Int, delay: Double)]
    private let longestEntryDate: String?

    init(data: YearInReviewDiaryData) {
        self.data = data
        streak = YearInReviewL10n.streak(data.longestWritingStreak)
        tags = data.topEmotionTags.prefix(3).enumerated().map { rank, tag in
            (tag.id, (rank + 1).formatted(), tag.emoji + " #" + tag.localizedName, tag.count, 3.95 + Double(rank) * 0.35)
        }
        longestEntryDate = data.longestEntryDay?.date.formatted(date: .abbreviated, time: .omitted)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ReviewHeading(title: .diary, symbol: "text.book.closed.fill")
            ReviewHero(value: YearInReviewL10n.number(motion.count(data.uniqueDaysWritten, from: 0.2, duration: 1.05)), label: .diaryDays)
                .reviewBeat(from: 0.2)
            ReviewPanel {
                ReviewMetric(label: .characters, value: YearInReviewL10n.number(motion.count(data.totalCharacters, from: 1.5)))
                ReviewPill(text: streak, symbol: "pencil.line")
            }
            .reviewBeat(from: 1.5)
            ReviewPanel {
                Text(YearInReviewL10n.manuscript(motion.value(data.manuscriptPages, from: 2.65))).font(.headline)
                Text(data.paperbackBooks >= 1 ? YearInReviewL10n.paperBooks(motion.value(data.paperbackBooks, from: 2.65))
                                              : YearInReviewL10n.paperPages(motion.value(data.paperbackPages, from: 2.65)))
                if let day = data.longestEntryDay, let longestEntryDate {
                    Divider()
                    ReviewMetric(label: .longestEntry, value: longestEntryDate)
                    ReviewMetric(label: .characters, value: YearInReviewL10n.number(motion.count(day.characterCount, from: 2.65)))
                }
            }
            .reviewBeat(from: 2.65)
            if !tags.isEmpty {
                ReviewPanel {
                    Text(YearInReviewL10n.emotionTags.text).font(.headline)
                    ForEach(tags, id: \.id) { tag in
                        HStack {
                            Text(verbatim: tag.rank).font(.caption.monospacedDigit())
                            Text(verbatim: tag.name).fontWeight(.semibold)
                            Spacer()
                            Text(verbatim: YearInReviewL10n.number(motion.count(tag.count, from: tag.delay))).monospacedDigit()
                        }.accessibilityElement(children: .combine)
                            .reviewBeat(from: tag.delay, scale: 0.9)
                    }
                }
                .reviewBeat(from: 3.8)
            }
        }
    }
}
