import SwiftUI

struct YearInReviewBannerView: View {
    let year: Int
    let open: () -> Void
    let hide: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .topTrailing) {
                Button { open() } label: {
                    HStack(spacing: 16) {
                        Image(systemName: "book.pages.fill").font(.title).foregroundStyle(.purple)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(YearInReviewL10n.bannerTitle(year)).font(.subheadline.weight(.semibold))
                            Text(YearInReviewL10n.bannerSubtitle.text).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.purple.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                    .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(.purple.opacity(0.3)) }
                }
                .buttonStyle(.plain)
                Button {
                    hide()
                } label: {
                    Image(systemName: "xmark.circle.fill").font(.title3)
                        .symbolRenderingMode(.palette).foregroundStyle(.secondary, .background)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain).offset(x: 17, y: -17)
                .accessibilityLabel(YearInReviewL10n.hideBanner.text)
            }
            Text(YearInReviewL10n.bannerFootnote.text)
                .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
}
