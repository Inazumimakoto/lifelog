import SwiftUI

struct YearInReviewShareCardSlideView: View {
    private let filtered: YearInReviewShareSummary
    private let path: String?
    let edit: () -> Void

    @State private var backgroundPhoto: UIImage?
    @State private var loadedPhotoPath: String?

    init(summary: YearInReviewShareSummary, options: YearInReviewShareOptions, edit: @escaping () -> Void) {
        filtered = summary.applying(options)
        path = filtered.representativePhotoIsVideo ? nil : filtered.representativePhotoPath
        self.edit = edit
    }

    var body: some View {
        VStack(spacing: 22) {
            ReviewHeading(title: .shareCardTitle, symbol: "square.and.arrow.up").allowsHitTesting(false)
            GeometryReader { viewport in
                YearInReviewShareCardView(filteredSummary: filtered, backgroundPhoto: loadedPhotoPath == path ? backgroundPhoto : nil)
                    .scaleEffect(viewport.size.width / YearInReviewShareCardView.size.width, anchor: .topLeading)
                    .frame(width: viewport.size.width, height: viewport.size.height, alignment: .topLeading)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .aspectRatio(YearInReviewShareCardView.size, contentMode: .fit)
            .frame(maxWidth: 230)
            .shadow(color: .black.opacity(0.38), radius: 14, y: 8)
            .modifier(CardTilt())
            .reviewBeat(from: 0.45, duration: 0.85, offsetY: 32)
            .allowsHitTesting(false)

            ReviewActionButton(title: YearInReviewL10n.editShareCard.text, symbol: "square.and.arrow.up", action: edit)
                .reviewBeat(from: 1.8)
        }
        .task(id: path) {
            guard let path else {
                backgroundPhoto = nil
                loadedPhotoPath = nil
                return
            }
            let photo = await PhotoStorage.loadThumbnail(at: path, usage: .yearInReview)
            guard !_Concurrency.Task.isCancelled else { return }
            backgroundPhoto = photo
            loadedPhotoPath = path
        }
    }
}

private struct CardTilt: ViewModifier {
    @Environment(\.reviewMotion) private var motion

    func body(content: Content) -> some View {
        content.rotationEffect(.degrees(-3 * (1 - motion.value(1, from: 0.45))))
    }
}
