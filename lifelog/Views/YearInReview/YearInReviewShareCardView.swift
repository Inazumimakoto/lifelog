import SwiftUI

/// Render only the user-filtered projection. Personality evidence can contain private tag names.
struct YearInReviewShareCardView: View {
    static let size = CGSize(width: 360, height: 640)
    let filteredSummary: YearInReviewShareSummary
    var backgroundPhoto: UIImage?

    private struct Metric {
        let label: String
        let value: String
    }

    private let metrics: [Metric]
    private let activeDays: String
    private let distance: String?
    private let personalityTitle: String
    private let year: String
    private let tagLabels: [(id: UUID, text: String)]
    private let grass: [(color: Color, height: CGFloat)]

    init(filteredSummary: YearInReviewShareSummary, backgroundPhoto: UIImage? = nil) {
        self.filteredSummary = filteredSummary
        self.backgroundPhoto = backgroundPhoto
        year = String(filteredSummary.year)
        activeDays = YearInReviewL10n.activeDays(filteredSummary.activeDaysCount)
        personalityTitle = YearInReviewL10n.personality(filteredSummary.personality.kind).title.text
        distance = (filteredSummary.totalSteps ?? 0) > 0 ? filteredSummary.distanceComparison.map { YearInReviewL10n.comparison($0) } : nil
        let values: [(YearInReviewL10n, Int)] = [
            (.events, filteredSummary.totalEvents), (.tasks, filteredSummary.completedTasksCount),
            (.steps, filteredSummary.totalSteps ?? 0), (.diaryDays, filteredSummary.diaryDaysCount),
            (.checkIns, filteredSummary.habitCompletionsCount), (.spots, filteredSummary.uniqueSpotsCount)
        ]
        metrics = values.compactMap { label, value in
            value > 0 ? Metric(label: label.text, value: value.formatted()) : nil
        }
        tagLabels = filteredSummary.topEmotionTags.prefix(3).map { ($0.id, $0.emoji + " #" + $0.localizedName) }
        let palette = HabitContributionPalette.colors(for: .dark)
        grass = filteredSummary.miniGrassLevels.map { ($0 == 0 ? .white.opacity(0.28) : palette[$0], CGFloat(4 + $0 * 5)) }
    }

    var body: some View {
        let personality = filteredSummary.personality
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: year).font(.system(size: 46, weight: .black, design: .serif))
                Spacer()
                Text(YearInReviewL10n.title.text).font(.subheadline.bold()).multilineTextAlignment(.trailing)
            }
            Divider().overlay(.white.opacity(0.55))
            Image(systemName: personality.kind.symbolName)
                .font(.system(size: 32, weight: .medium)).frame(width: 55, height: 55)
                .background(.white.opacity(0.18), in: Circle())
            Text(YearInReviewL10n.lifeType.text).font(.caption.bold())
            Text(verbatim: personalityTitle)
                .font(.system(size: 32, weight: .bold, design: .serif))
                .lineLimit(2).minimumScaleFactor(0.7)
            Text(verbatim: activeDays).font(.headline)

            let stats = metrics
            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
                ForEach(0..<((stats.count + 1) / 2), id: \.self) { row in
                    GridRow {
                        ForEach(0..<2) { column in
                            let index = row * 2 + column
                            if stats.indices.contains(index) {
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(verbatim: stats[index].value).font(.title3.bold().monospacedDigit())
                                    Text(verbatim: stats[index].label).font(.caption).lineLimit(2).minimumScaleFactor(0.8)
                                }.frame(maxWidth: .infinity, alignment: .leading)
                            } else { Color.clear.frame(height: 1) }
                        }
                    }
                }
            }
            if let distance {
                Text(verbatim: distance).font(.caption.weight(.medium)).lineLimit(2)
            }
            if let place = filteredSummary.topPlaceName {
                Label(place, systemImage: "mappin").font(.footnote.bold()).lineLimit(1)
                    .padding(.horizontal, 9).padding(.vertical, 4).background(.white.opacity(0.18), in: Capsule())
            }
            if !filteredSummary.topEmotionTags.isEmpty {
                HStack(spacing: 5) {
                    ForEach(tagLabels, id: \.id) { tag in
                        Text(verbatim: tag.text)
                            .lineLimit(1).font(.caption2.bold()).minimumScaleFactor(0.8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            Spacer(minLength: 0)
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(grass.indices, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(grass[index].color)
                        .frame(height: grass[index].height)
                }
            }
            HStack {
                Image(systemName: "book.pages.fill")
                Text(verbatim: "lifelify").font(.headline.bold())
            }
        }
        .padding(24)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .foregroundStyle(.white)
        .background {
            YearInReviewBackdrop(slide: .cover)
                .overlay {
                    if filteredSummary.representativePhotoPath != nil, !filteredSummary.representativePhotoIsVideo, let backgroundPhoto {
                        Image(uiImage: backgroundPhoto).resizable().scaledToFill().blur(radius: 5)
                            .overlay(.black.opacity(0.69))
                    }
                }.clipped()
        }
        .clipped()
        .environment(\.dynamicTypeSize, .medium)
        .environment(\.colorScheme, .dark)
    }
}
