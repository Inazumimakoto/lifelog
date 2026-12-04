import Photos
import SwiftUI

struct YearInReviewShareSheet: View {
    let rawSummary: YearInReviewShareSummary
    @Binding var options: YearInReviewShareOptions
    private let photoLabels: [String: (month: String, date: String)]

    init(rawSummary: YearInReviewShareSummary, options: Binding<YearInReviewShareOptions>) {
        self.rawSummary = rawSummary
        _options = options
        photoLabels = Dictionary(uniqueKeysWithValues: rawSummary.photoCandidates.map {
            ($0.path, (YearInReviewL10n.month($0.month, year: rawSummary.year), $0.date.formatted(date: .long, time: .omitted)))
        })
    }

    @Environment(\.dismiss) private var dismiss
    @State private var rendered: RenderedCard?
    @State private var export: RenderedCard?
    @State private var representativePhoto: UIImage?
    @State private var loadedPhotoPath: String?
    @State private var failedPhotoPaths: Set<String> = []

    @State private var isSaving = false
    @State private var savedCardID: UUID?
    @State private var saveError: YearInReviewL10n?

    private struct CardInput: Equatable {
        let summary: YearInReviewShareSummary
        let photo: UIImage?
        let isLoadingPhoto: Bool
    }

    private struct RenderedCard: Identifiable {
        let id = UUID()
        let input: CardInput
        let image: UIImage
    }

    var body: some View {
        let filtered = rawSummary.applying(options)
        let path = filtered.representativePhotoIsVideo ? nil : filtered.representativePhotoPath
        let didFinishLoadingPhoto = path != nil && loadedPhotoPath == path
        let wantsPhoto = path != nil
        let input = CardInput(summary: filtered, photo: wantsPhoto && didFinishLoadingPhoto ? representativePhoto : nil,
                              isLoadingPhoto: wantsPhoto && !didFinishLoadingPhoto)
        let card = YearInReviewShareCardView(filteredSummary: input.summary, backgroundPhoto: input.photo)
        let currentCard = rendered?.input == input ? rendered : nil
        let saved = savedCardID != nil && savedCardID == currentCard?.id
        let showsPhotoToggle = !rawSummary.photoCandidates.isEmpty || (hasPhoto && !failedPhotoPaths.contains(rawSummary.representativePhotoPath ?? ""))
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    GeometryReader { proxy in
                        let scale = proxy.size.width / YearInReviewShareCardView.size.width
                        card
                            .scaleEffect(scale, anchor: .topLeading)
                            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .aspectRatio(YearInReviewShareCardView.size, contentMode: .fit)
                    .frame(maxWidth: options.includeRepresentativePhoto && !rawSummary.photoCandidates.isEmpty ? 192 : 250)
                    .frame(maxWidth: .infinity)
                    if rawSummary.topPlaceName != nil || showsPhotoToggle || !rawSummary.topEmotionTags.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(YearInReviewL10n.privacy.text).font(.headline)
                            if rawSummary.topPlaceName != nil {
                                Toggle(YearInReviewL10n.includePlace.text, isOn: $options.includeTopPlaceName)
                            }
                            if showsPhotoToggle {
                                Toggle(YearInReviewL10n.includePhoto.text, isOn: $options.includeRepresentativePhoto)
                                if options.includeRepresentativePhoto && !rawSummary.photoCandidates.isEmpty { photoPicker(selectedPath: path) }
                            }
                            if !rawSummary.topEmotionTags.isEmpty {
                                Toggle(YearInReviewL10n.includeTags.text, isOn: $options.includeEmotionTags)
                            }
                        }
                    }
                    Button {
                        guard let currentCard else { return }
                        _Concurrency.Task { await saveToPhotos(currentCard) }
                    } label: {
                        Label(saved ? YearInReviewL10n.photoSaved.text : YearInReviewL10n.savePhoto.text,
                              systemImage: saved ? "checkmark" : "square.and.arrow.down")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .disabled(isSaving || currentCard == nil || saved)
                }.padding()
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    export = currentCard
                } label: {
                    Label(YearInReviewL10n.share.text, systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).controlSize(.large).padding(.horizontal)
                .disabled(currentCard == nil)
            }
            .navigationTitle(YearInReviewL10n.makeCard.text)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(YearInReviewL10n.close.text) { dismiss() } }
            }
        }
        .task(id: path) {
            guard let path else {
                representativePhoto = nil
                loadedPhotoPath = nil
                return
            }
            if loadedPhotoPath == path, representativePhoto != nil { return }
            let photo = await PhotoStorage.loadThumbnail(at: path, usage: .yearInReview)
            guard !_Concurrency.Task.isCancelled else { return }
            representativePhoto = photo
            loadedPhotoPath = path
            if photo == nil {
                failedPhotoPaths.insert(path)
                if rawSummary.photoCandidates.isEmpty { options.includeRepresentativePhoto = false }
            } else {
                failedPhotoPaths.remove(path)
            }
        }
        .task(id: input) {
            guard !_Concurrency.Task.isCancelled, !input.isLoadingPhoto, rendered?.input != input else { return }
            if wantsPhoto, input.photo == nil,
               let fallback = rawSummary.photoCandidates.first(where: { !failedPhotoPaths.contains($0.path) }) {
                options.selectedPhotoPath = fallback.path
                return
            }
            // Keep the interactive preview immediate; render only the last requested export.
            do { try await _Concurrency.Task.sleep(for: .milliseconds(100)) } catch { return }
            guard !_Concurrency.Task.isCancelled else { return }
            let renderer = ImageRenderer(content: card)
            renderer.scale = 3
            renderer.isOpaque = true
            if let image = renderer.uiImage {
                rendered = RenderedCard(input: input, image: image)
            }
        }
        .alert(YearInReviewL10n.savePhoto.text, isPresented: Binding(
            get: { saveError != nil }, set: { if !$0 { saveError = nil } }
        )) {
            Button(YearInReviewL10n.close.text, role: .cancel) {}
        } message: {
            Text(saveError?.text ?? "")
        }
        .sheet(item: $export) { card in ShareSheet(items: [card.image]) }
    }

    static func savePermissionError(for status: PHAuthorizationStatus) -> YearInReviewL10n? {
        switch status {
        case .authorized, .limited: nil
        case .restricted: .photoRestricted
        case .denied: .photoDenied
        case .notDetermined: .photoFailed
        @unknown default: .photoFailed
        }
    }

    private func saveToPhotos(_ card: RenderedCard) async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        if let error = Self.savePermissionError(for: status) {
            saveError = error
            return
        }
        do {
            let image = card.image
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
            savedCardID = card.id
        } catch {
            saveError = .photoFailed
        }
    }

    private func photoPicker(selectedPath: String?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(YearInReviewL10n.choosePhoto.text).font(.subheadline.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 8) {
                    ForEach(rawSummary.photoCandidates) { candidate in
                        let selected = selectedPath == candidate.path
                        Button {
                            options.selectedPhotoPath = candidate.path
                        } label: {
                            YearInReviewMediaThumbnailView(path: candidate.path, isVideo: false)
                                .frame(width: 64, height: 80)
                                .overlay(alignment: .bottomLeading) {
                                    Text(verbatim: photoLabels[candidate.path]?.month ?? "")
                                        .font(.caption2.bold()).padding(3)
                                        .background(.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 4)).padding(4)
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay {
                                    if selected { RoundedRectangle(cornerRadius: 10).strokeBorder(Color.accentColor, lineWidth: 3) }
                                }
                                .overlay(alignment: .topTrailing) {
                                    if selected {
                                        Image(systemName: "checkmark.circle.fill").symbolRenderingMode(.palette)
                                            .foregroundStyle(.white, Color.accentColor).padding(4)
                                    }
                                }
                                .contentShape(RoundedRectangle(cornerRadius: 10))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(photoLabels[candidate.path]?.date ?? "")
                        .accessibilityAddTraits(selected ? .isSelected : [])
                    }
                }
            }
        }
    }

    private var hasPhoto: Bool {
        rawSummary.representativePhotoPath != nil && !rawSummary.representativePhotoIsVideo
    }
}
