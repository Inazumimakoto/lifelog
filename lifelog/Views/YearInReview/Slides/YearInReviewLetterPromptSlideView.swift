import SwiftUI

struct YearInReviewLetterPromptSlideView: View {
    let data: YearInReviewLetterPromptData
    let write: () -> Void
    @Environment(\.reviewMotion) private var motion

    private let invitation: String
    private let writeTitle: String
    private let anniversaries: [(id: UUID, title: String, date: String)]

    init(data: YearInReviewLetterPromptData, write: @escaping () -> Void) {
        self.data = data
        self.write = write
        invitation = YearInReviewL10n.letterInvitation(data.nextYear)
        writeTitle = YearInReviewL10n.writeLetter(data.nextYear)
        anniversaries = data.anniversariesCelebrated.prefix(3).map { ($0.id, $0.title, $0.date.formatted(.dateTime.month().day())) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 22) {
                ReviewHeading(title: .futureLetter, symbol: "envelope.fill")
                Text(verbatim: invitation)
                    .font(.largeTitle.weight(.semibold)).fontDesign(.serif).fixedSize(horizontal: false, vertical: true)
                    .reviewBeat(from: 0.4)
                if data.lettersWrittenCount > 0 || data.lettersOpenedCount > 0 ||
                    data.sharedLettersReceivedCount > 0 || !data.anniversariesCelebrated.isEmpty {
                    ReviewPanel {
                        if data.lettersWrittenCount > 0 {
                            ReviewMetric(label: .writtenLetters, value: YearInReviewL10n.number(motion.count(data.lettersWrittenCount, from: 1.6)))
                        }
                        if data.lettersOpenedCount > 0 {
                            ReviewMetric(label: .openedLetters, value: YearInReviewL10n.number(motion.count(data.lettersOpenedCount, from: 1.6)))
                        }
                        if data.sharedLettersReceivedCount > 0 {
                            ReviewMetric(label: .receivedLetters, value: YearInReviewL10n.number(motion.count(data.sharedLettersReceivedCount, from: 1.6)))
                        }
                        if !data.anniversariesCelebrated.isEmpty {
                            Text(YearInReviewL10n.anniversaries.text).font(.headline)
                            ForEach(anniversaries, id: \.id) { anniversary in
                                LabeledContent {
                                    Text(verbatim: anniversary.date)
                                } label: { Text(verbatim: anniversary.title) }
                            }
                        }
                    }
                    .reviewBeat(from: 1.6)
                }
            }
            .allowsHitTesting(false)
            ReviewActionButton(title: writeTitle, symbol: "envelope.open.fill", action: write)
                .reviewBeat(from: 2.85)
        }
    }
}
