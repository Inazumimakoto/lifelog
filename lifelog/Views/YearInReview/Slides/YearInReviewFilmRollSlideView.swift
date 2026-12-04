import SwiftUI

struct YearInReviewFilmRollSlideView: View {
    let data: YearInReviewPhotoFilmRollData
    private let months: [Int: String]
    private let photos: String
    private let videos: String

    init(data: YearInReviewPhotoFilmRollData, year: Int) {
        self.data = data
        months = Dictionary(uniqueKeysWithValues: data.months.map { ($0.month, YearInReviewL10n.month($0.month, year: year)) })
        photos = YearInReviewL10n.photos.text + " · " + data.totalPhotoCount.formatted()
        videos = YearInReviewL10n.videos.text + " · " + data.totalVideoCount.formatted()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ReviewHeading(title: .filmRoll, symbol: "film.stack")
            ReviewMotionReader { motion in
                ReviewHero(value: YearInReviewL10n.number(motion.count(data.totalMediaCount, from: 0.2, duration: 1.05)), label: .media)
            }
            .reviewBeat(from: 0.2)
            HStack {
                ReviewPill(text: photos, symbol: "photo")
                ReviewPill(text: videos, symbol: "film")
            }
            .reviewBeat(from: 1.5)
            VStack(spacing: 7) {
                perforations
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 3), spacing: 5) {
                    ForEach(data.months) { tile in
                        Rectangle().fill(.clear).aspectRatio(1.35, contentMode: .fit)
                            .overlay {
                                if let path = tile.representativeMediaPath {
                                    YearInReviewMediaThumbnailView(path: path, isVideo: tile.isVideo)
                                } else {
                                    LinearGradient(colors: [.brown.opacity(0.8), .indigo.opacity(0.45)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                                        .overlay {
                                            if let mood = tile.fallbackMood { Text(verbatim: mood.emoji).font(.title2) }
                                            else { Image(systemName: "circle.dotted").foregroundStyle(.white.opacity(0.45)) }
                                        }
                                }
                            }
                            .overlay(alignment: .bottomLeading) {
                                Text(verbatim: months[tile.month] ?? "")
                                    .font(.caption.bold()).padding(.horizontal, 5).padding(.vertical, 2)
                                    .background(.black.opacity(0.75), in: RoundedRectangle(cornerRadius: 4)).padding(4)
                            }
                            .clipShape(RoundedRectangle(cornerRadius: 5))
                            .accessibilityElement(children: .combine)
                            .reviewBeat(from: 2.65 + Double(tile.month - 1) * 0.14, offsetY: 11, scale: 0.87)
                    }
                }
                perforations
            }
            .padding(7).background(.black.opacity(0.72), in: RoundedRectangle(cornerRadius: 12))
            .reviewBeat(from: 2.5)
        }
    }

    private var perforations: some View {
        HStack {
            ForEach(0..<14) { _ in
                RoundedRectangle(cornerRadius: 1).fill(.white.opacity(0.38)).frame(height: 4)
            }
        }.accessibilityHidden(true)
    }
}
