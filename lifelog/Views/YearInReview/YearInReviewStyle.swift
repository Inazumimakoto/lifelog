import SwiftUI

extension YearInReviewSlide.ID {
    var color: Color {
        switch self {
        case .cover: Color(red: 0.56, green: 0.23, blue: 0.87)
        case .scheduleAndTasks, .busiestWeek: Color(red: 0.10, green: 0.32, blue: 0.86)
        case .habits: Color(red: 0.02, green: 0.43, blue: 0.25)
        case .diaryAndEmotions: Color(red: 0.65, green: 0.18, blue: 0.36)
        case .moodWave: Color(red: 0.32, green: 0.22, blue: 0.74)
        case .photoFilmRoll: Color(red: 0.58, green: 0.31, blue: 0.14)
        case .footprintMap: Color(red: 0.04, green: 0.36, blue: 0.48)
        case .homePlaces: Color(red: 0.62, green: 0.22, blue: 0.18)
        case .stepsHighlight, .mostWalkedDay: Color(red: 0.37, green: 0.42, blue: 0.05)
        case .sleepAndFitness: Color(red: 0.13, green: 0.24, blue: 0.58)
        case .personality: Color(red: 0.65, green: 0.17, blue: 0.65)
        case .shareCard, .letterPrompt, .closing: Color(red: 0.60, green: 0.27, blue: 0.35)
        }
    }
}

struct YearInReviewBackdrop: View {
    let slide: YearInReviewSlide.ID
    var elapsed: TimeInterval = 0

    var body: some View {
        ZStack {
            Color(red: 0.045, green: 0.039, blue: 0.089)
            RadialGradient(colors: [slide.color, slide.color.opacity(0.4), .clear],
                           center: .topTrailing, startRadius: 5, endRadius: 740)
            ReviewBackdropRings()
                .rotationEffect(.degrees(8 + elapsed * 1.5))
                .visualEffect { rings, geometry in
                    rings.offset(x: geometry.size.width * 0.6, y: -geometry.size.height * 0.28)
                }
        }
        .clipped()
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

private struct ReviewBackdropRings: View {
    var body: some View {
        Canvas { context, size in
            context.translateBy(x: size.width / 2, y: size.height / 2)
            for ring in 0..<7 {
                let diameter = max(size.width * 0.6, 160) + CGFloat(ring) * 21
                let rect = CGRect(x: -diameter / 2, y: -diameter * 0.46, width: diameter, height: diameter * 0.92)
                context.stroke(Path(ellipseIn: rect), with: .color(.white.opacity(0.11)), lineWidth: 1)
            }
        }
        .drawingGroup()
    }
}

struct ReviewHeading: View {
    let title: YearInReviewL10n
    let symbol: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Image(systemName: symbol).font(.title2).accessibilityHidden(true)
                .reviewBeat(from: 0, offsetY: 7, scale: 0.78)
            Text(title.text).font(.title.bold()).fontDesign(.rounded)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1).minimumScaleFactor(0.72)
                .reviewBeat(from: 0, offsetY: 6)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ReviewPanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 20).fill(.black.opacity(0.26)).allowsHitTesting(false)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 20).strokeBorder(.white.opacity(0.15)).allowsHitTesting(false)
            }
    }
}

struct ReviewMetric: View {
    let label: YearInReviewL10n
    let value: String

    var body: some View {
        LabeledContent {
            Text(verbatim: value).fontWeight(.bold).monospacedDigit()
        } label: {
            Text(label.text)
        }
        .foregroundStyle(.white)
        .accessibilityElement(children: .combine)
    }
}

struct ReviewHero: View {
    let value: String
    let label: YearInReviewL10n
    @ScaledMetric(relativeTo: .largeTitle) private var size = 62

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: value).font(.system(size: size, weight: .heavy, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.45)
            Text(label.text).font(.headline)
        }
        .accessibilityElement(children: .combine)
    }
}

struct ReviewPill: View {
    let text: String
    var symbol: String?
    var color = Color.white

    var body: some View {
        HStack(spacing: 6) {
            if let symbol { Image(systemName: symbol).accessibilityHidden(true) }
            Text(verbatim: text)
        }
        .font(.subheadline.weight(.semibold))
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(color.opacity(0.22), in: Capsule())
        .overlay { Capsule().strokeBorder(color.opacity(0.60)) }
    }
}

/// Tags wrap onto the next line at larger text sizes.
struct ReviewTagLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(width: proposal.width ?? .infinity, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(width: bounds.width, subviews: subviews)
        for (view, frame) in zip(subviews, result.frames) {
            view.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                       proposal: ProposedViewSize(frame.size))
        }
    }

    private func layout(width: CGFloat, subviews: Subviews) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, bottom: CGFloat = 0, right: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.init(width: width.isFinite ? width : nil, height: nil))
            if x > 0 && x + size.width > width {
                x = 0
                y = bottom + 7
            }
            let rect = CGRect(origin: CGPoint(x: x, y: y), size: size)
            frames.append(rect)
            x = rect.maxX + 7
            right = max(right, rect.maxX)
            bottom = max(bottom, rect.maxY)
        }
        return (frames, CGSize(width: right, height: bottom))
    }
}

struct ReviewDayMemory: View {
    let dateText: String
    let mood: MoodLevel?
    let locations: [String]
    let mediaPath: String?
    let isVideo: Bool
    let photoHeight: CGFloat

    init(date: Date, mood: MoodLevel?, locations: [String], mediaPath: String?, isVideo: Bool, photoHeight: CGFloat = 150) {
        dateText = date.formatted(date: .long, time: .omitted)
        self.mood = mood
        self.locations = locations
        self.mediaPath = mediaPath
        self.isVideo = isVideo
        self.photoHeight = photoHeight
    }

    var body: some View {
        HStack {
            Text(verbatim: dateText).font(.headline)
            if let mood { Text(verbatim: mood.emoji) }
        }
        .allowsHitTesting(false)
        if let mediaPath {
            YearInReviewMediaThumbnailView(path: mediaPath, isVideo: isVideo)
                .frame(height: photoHeight).clipShape(RoundedRectangle(cornerRadius: 12))
                .allowsHitTesting(false)
        }
        if !locations.isEmpty {
            ViewThatFits(in: .horizontal) {
                locationPills.fixedSize().allowsHitTesting(false)
                ScrollView(.horizontal, showsIndicators: false) { locationPills }
            }
        }
    }

    private var locationPills: some View {
        HStack(spacing: 7) {
            ForEach(locations, id: \.self) { name in ReviewPill(text: name, symbol: "mappin") }
        }
    }
}

struct ReviewActionButton: View {
    let title: String
    let symbol: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.headline).multilineTextAlignment(.center)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 48)
                .foregroundStyle(.black).background(.white, in: RoundedRectangle(cornerRadius: 16))
                .contentShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}
