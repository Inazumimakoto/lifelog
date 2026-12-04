import SwiftUI

struct YearInReviewHomePlacesSlideView: View {
    private struct PlaceRow: Identifiable {
        let place: YearInReviewRankedPlace
        let rank: String
        let rankColor: Color
        let tag: String?
        let tagColor: Color
        let delay: Double
        let duration: Double
        let barDelay: Double
        let ratio: Double
        var id: String { place.id }
    }
    private struct TagRow: Identifiable {
        let name: String
        let count: Int
        let color: Color
        let delay: Double
        let id: String
    }
    private let places: [PlaceRow]
    private let tags: [TagRow]

    init(data: YearInReviewHomePlacesData) {
        let highest = Double(max(1, data.topPlaces.first?.visitCount ?? 1))
        places = data.topPlaces.prefix(3).enumerated().map { index, place in
            let delay = index == 0 ? 0.2 : 2.15 + Double(index - 1) * 0.9
            return PlaceRow(place: place, rank: "#" + String(index + 1), rankColor: [Color.yellow, .white, .orange][index],
                            tag: place.dominantTagName.map { BuiltInDisplayName.locationVisitTag($0) },
                            tagColor: Color(hex: place.dominantTagColorHex ?? "") ?? .white,
                            delay: delay, duration: index == 0 ? 1.05 : 0.75, barDelay: index == 0 ? 1.5 : delay,
                            ratio: Double(place.visitCount) / highest)
        }
        tags = data.topVisitTags.prefix(5).enumerated().map { index, tag in
            TagRow(name: BuiltInDisplayName.locationVisitTag(tag.name), count: tag.count, color: Color(hex: tag.colorHex ?? "") ?? .white,
                   delay: 4.2 + Double(index) * 0.22, id: tag.id)
        }
    }

    @Environment(\.reviewMotion) private var motion

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            ReviewHeading(title: .homePlaces, symbol: "house.and.flag.fill")
            ForEach(places) { row in
                ReviewPanel {
                    HStack(alignment: .top, spacing: 12) {
                        Text(verbatim: row.rank)
                            .font(.title.bold().monospacedDigit())
                            .foregroundStyle(row.rankColor)
                        VStack(alignment: .leading, spacing: 7) {
                            Text(verbatim: row.place.name).font(.title3.bold())
                            ReviewMetric(label: .visits, value: YearInReviewL10n.number(motion.count(row.place.visitCount, from: row.delay, duration: row.duration)))
                            if let tag = row.tag {
                                ReviewPill(text: tag, symbol: "tag.fill",
                                           color: row.tagColor)
                                    .reviewBeat(from: row.barDelay)
                            }
                        }
                    }
                    YearInReviewAnimatedBar(targetRatio: row.ratio,
                                            delay: row.barDelay, duration: 0.65, color: .orange)
                        .reviewBeat(from: row.barDelay)
                }
                .reviewBeat(from: row.delay)
            }
            if !tags.isEmpty {
                Text(YearInReviewL10n.visitTags.text).font(.headline).reviewBeat(from: 4.05)
                ReviewTagLayout {
                    ForEach(tags) { tag in
                        ReviewPill(text: YearInReviewL10n.tagEvidence(displayName: tag.name, count: motion.count(tag.count, from: tag.delay)),
                                   color: tag.color)
                            .reviewBeat(from: tag.delay)
                    }
                }
            }
        }
    }
}
