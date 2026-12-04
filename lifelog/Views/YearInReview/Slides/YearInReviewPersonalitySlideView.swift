import SwiftUI

struct YearInReviewPersonalitySlideView: View {
    let data: YearInReviewPersonality
    let openCatalog: () -> Void
    @Environment(\.reviewMotion) private var motion
    private let names: [YearInReviewPersonalityKind: String]
    private let detail: String
    private let evidenceText: [String]

    init(data: YearInReviewPersonality, openCatalog: @escaping () -> Void) {
        self.data = data
        self.openCatalog = openCatalog
        names = Dictionary(uniqueKeysWithValues: YearInReviewPersonalityKind.allCases.map { ($0, YearInReviewL10n.personality($0).title.text) })
        detail = YearInReviewL10n.personality(data.kind).detail.text
        evidenceText = data.evidence.prefix(3).map { YearInReviewL10n.evidence($0) }
    }

    nonisolated enum RevealState: Equatable {
        case preview
        case roulette(YearInReviewPersonalityKind)
        case locked(YearInReviewPersonalityKind)
        case explanation
    }

    private nonisolated static let rouletteStart = 0.95
    private nonisolated static let lockTime = 3.25
    private nonisolated static let explanationTime = 4.85
    private nonisolated static let hops = [1.04, 1.15, 1.29, 1.46, 1.67, 1.92, 2.22, 2.58, 3.01]

    nonisolated static func revealState(
        elapsed: TimeInterval, kind: YearInReviewPersonalityKind, reduceMotion: Bool
    ) -> RevealState {
        if reduceMotion || elapsed >= explanationTime { return .explanation }
        if elapsed < rouletteStart { return .preview }
        if elapsed >= lockTime { return .locked(kind) }
        let kinds = YearInReviewPersonalityKind.allCases
        let winner = kinds.firstIndex(of: kind)!
        let hopsLeft = hops.count { $0 > elapsed }
        return .roulette(kinds[(winner + kinds.count - hopsLeft % kinds.count) % kinds.count])
    }

    var body: some View {
        let state = Self.revealState(elapsed: motion.elapsed, kind: data.kind, reduceMotion: motion.reduceMotion)
        let glide = motion.value(1, from: Self.explanationTime, duration: 0.65)
        VStack(spacing: 18) {
            ReviewHeading(title: .lifeType, symbol: "person.crop.circle").allowsHitTesting(false)
            ZStack {
                if !motion.reduceMotion {
                    showcase(state)
                        .opacity(1 - glide).scaleEffect(1 - 0.06 * glide)
                        .accessibilityHidden(state == .explanation)
                        .allowsHitTesting(false)
                }
                result
                    .opacity(glide).scaleEffect(0.94 + 0.06 * glide)
                    .accessibilityHidden(glide == 0).allowsHitTesting(glide > 0)
            }
        }
        .onChange(of: state) { previous, current in
            if case .roulette = previous, case .locked = current { HapticManager.medium() }
        }
    }

    private func showcase(_ state: RevealState) -> some View {
        let highlighted: YearInReviewPersonalityKind?
        switch state {
        case .preview: highlighted = nil
        case .roulette(let kind), .locked(let kind): highlighted = kind
        case .explanation: highlighted = data.kind
        }
        let lock = motion.value(1, from: Self.lockTime, duration: 0.32)
        return LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            ForEach(YearInReviewPersonalityKind.allCases) { kind in
                let lit = kind == highlighted
                let winner = kind == data.kind
                let accent = kind.accent
                VStack(spacing: 6) {
                    Image(systemName: kind.symbolName).font(.title2.bold()).foregroundStyle(accent)
                        .accessibilityHidden(true)
                    Text(verbatim: names[kind] ?? "")
                        .font(.subheadline.bold()).multilineTextAlignment(.center)
                }
                .padding(.horizontal, 5).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 68)
                .background {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(lit ? accent.opacity(0.3 + 0.15 * lock) : .black.opacity(0.3))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 15)
                        .strokeBorder(lit ? accent : .white.opacity(0.24), lineWidth: lit ? 2.5 : 1)
                }
                .shadow(color: lit ? accent.opacity(0.5 + 0.25 * lock) : .clear, radius: 6 + 5 * lock)
                .saturation(winner ? 1 : 1 - lock)
                .opacity(winner ? 1 : 1 - 0.76 * lock)
                .scaleEffect(1 + (winner ? 0.06 : -0.06) * lock)
            }
        }
        .reviewBeat(from: 0.08, duration: 0.45, offsetY: 12, scale: 0.97)
    }

    private var result: some View {
        let accent = data.kind.accent
        return VStack(spacing: 14) {
            VStack(spacing: 14) {
                Image(systemName: data.kind.symbolName)
                    .font(.system(size: 42, weight: .semibold))
                    .frame(width: 94, height: 94)
                    .background(LinearGradient(colors: [accent.opacity(0.8), .black.opacity(0.4)],
                                               startPoint: .topLeading, endPoint: .bottomTrailing), in: Circle())
                    .overlay { Circle().strokeBorder(accent, lineWidth: 2) }
                    .shadow(color: accent.opacity(0.6), radius: 15)
                    .accessibilityHidden(true)
                Text(verbatim: names[data.kind] ?? "").font(.largeTitle.bold()).fontDesign(.serif).accessibilityAddTraits(.isHeader)
                Text(verbatim: detail).font(.title3).lineSpacing(2).reviewBeat(from: 5.3)
                VStack(spacing: 6) {
                    ForEach(evidenceText.indices, id: \.self) { index in
                        ReviewPill(text: evidenceText[index])
                            .reviewBeat(from: 6.2 + Double(index) * 0.55, scale: 0.88)
                    }
                }
            }
            .allowsHitTesting(false)
            Button(action: openCatalog) {
                ReviewPill(text: YearInReviewL10n.allTypes.text, symbol: "square.grid.2x2.fill", color: accent)
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain).reviewBeat(from: 8.2)
        }
        .multilineTextAlignment(.center)
    }
}
