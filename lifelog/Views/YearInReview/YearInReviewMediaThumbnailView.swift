import SwiftUI

/// PhotoStorage caches 512px ImageIO thumbnails and video frames. PhotoImageLoader
/// serializes decoding and shares pending reads across the story and its share sheet.
struct YearInReviewMediaThumbnailView: View {
    let path: String
    let isVideo: Bool
    @State private var loaded: (path: String, image: UIImage?)?

    var body: some View {
        Rectangle().fill(.white.opacity(0.07))
            .overlay {
                if loaded?.path == path, let image = loaded?.image {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(systemName: isVideo ? "film" : "photo").foregroundStyle(.white.opacity(0.6))
                }
            }
            .clipped()
            .overlay(alignment: .topTrailing) {
                if isVideo {
                    Image(systemName: "play.fill").font(.caption2)
                        .padding(6).background(.black.opacity(0.72), in: Circle()).padding(5)
                }
            }
            .accessibilityLabel(isVideo ? YearInReviewL10n.videos.text : YearInReviewL10n.photos.text)
            .task(id: path) {
                let preview = await PhotoStorage.loadThumbnail(at: path, usage: .yearInReview)
                if !_Concurrency.Task.isCancelled { loaded = (path, preview) }
            }
    }
}
