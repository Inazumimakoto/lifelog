import SwiftUI

extension YearInReviewPersonalityKind {
    var accent: Color {
        switch self {
        case .explorer: .mint
        case .habitMaster: .green
        case .taskCrusher: .orange
        case .storyteller: .pink
        case .nightCreator: .purple
        case .morningSprinter: .yellow
        case .socialConnector: .cyan
        case .balancedAllRounder: .indigo
        }
    }
}

struct YearInReviewPersonalityCatalogSheet: View {
    let year: Int
    let achieved: YearInReviewPersonalityKind
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(YearInReviewL10n.catalogTeaser(year + 1)).font(.title3.weight(.medium))
                        .padding(.bottom, 4)
                    ForEach(YearInReviewPersonalityKind.allCases) { kind in
                        let copy = YearInReviewL10n.personality(kind)
                        HStack(alignment: .top, spacing: 14) {
                            Image(systemName: kind.symbolName)
                                .font(.title2).foregroundStyle(kind.accent)
                                .frame(width: 44, height: 44)
                                .background(kind.accent.opacity(0.15), in: Circle())
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 8) {
                                Text(copy.title.text).font(.headline).accessibilityAddTraits(.isHeader)
                                Text(copy.detail.text).font(.subheadline)
                                if kind == achieved {
                                    Label(YearInReviewL10n.catalogBadge(year), systemImage: "checkmark.circle.fill")
                                        .font(.caption.bold()).foregroundStyle(kind.accent)
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(15)
                        .background(kind.accent.opacity(kind == achieved ? 0.16 : 0.07), in: RoundedRectangle(cornerRadius: 18))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18)
                                .strokeBorder(kind.accent.opacity(kind == achieved ? 0.85 : 0.18), lineWidth: kind == achieved ? 2 : 1)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .frame(maxWidth: 580).padding()
            }
            .navigationTitle(YearInReviewL10n.typeCatalog.text)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(YearInReviewL10n.close.text) { dismiss() } }
            }
        }
    }
}
