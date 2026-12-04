import SwiftUI

struct YearInReviewMostWalkedDaySlideView: View {
    let data: YearInReviewMostWalkedDay
    let hidesText: Bool
    private let memory: ReviewDayMemory

    init(data: YearInReviewMostWalkedDay, hidesText: Bool) {
        self.data = data
        self.hidesText = hidesText
        memory = ReviewDayMemory(date: data.date, mood: data.mood, locations: data.locationNames,
                                 mediaPath: data.photoPath, isVideo: data.isVideo)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ReviewHeading(title: .mostWalked, symbol: "shoeprints.fill").allowsHitTesting(false)
            ReviewMotionReader { motion in
                ReviewHero(value: YearInReviewL10n.number(motion.count(data.steps, from: 0.2, duration: 1.35)), label: .steps)
            }
                .reviewBeat(from: 0.2).allowsHitTesting(false)
            ReviewPanel {
                memory
                if !hidesText, let snippet = data.diarySnippet {
                    Text(verbatim: snippet).font(.callout.italic()).reviewBeat(from: 2.6).allowsHitTesting(false)
                }
            }
            .reviewBeat(from: 1.75)
        }
    }
}
