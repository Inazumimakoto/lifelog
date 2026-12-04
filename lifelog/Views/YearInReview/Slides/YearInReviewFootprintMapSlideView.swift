import MapKit
import SwiftUI

struct YearInReviewFootprintMapSlideView: View {
    let data: YearInReviewFootprintData
    let replay: () -> Void
    @Environment(\.reviewMotion) private var motion
    private let map: FootprintPinMap
    private let frames: [(date: String, evidence: String, spots: String, visits: String)]

    init(data: YearInReviewFootprintData, year: Int, replay: @escaping () -> Void) {
        self.data = data
        self.replay = replay
        let pins = Self.displayedPins(from: data.monthlyPins, farthestSpot: data.farthestSpot)
        map = FootprintPinMap(camera: Self.camera(for: data.monthlyPins), pins: pins)
        let totalWeight = pins.reduce(0.0) { $0 + Double($1.visitCount) }
        var weight = 0.0
        frames = (0...pins.count).map { count in
            let date: String
            if count > 0 {
                let pin = pins[count - 1]
                date = pin.firstVisitDate.formatted(.dateTime.month().day())
                weight += Double(pin.visitCount)
            } else {
                date = String(year)
            }
            let totals = Self.syncedTotals(revealedCount: count, pinCount: pins.count, weight: weight,
                                           totalWeight: totalWeight, data: data)
            return (date, YearInReviewL10n.spotEvidence(totals.spots), totals.spots.formatted(), totals.visits.formatted())
        }
    }

    var body: some View {
        let count = Self.revealedPinCount(totalPins: frames.count - 1, elapsed: motion.elapsed, reduceMotion: motion.reduceMotion)
        let frame = frames[count]
        VStack(alignment: .leading, spacing: 16) {
            ReviewHeading(title: .footprints, symbol: "map.fill").allowsHitTesting(false)
            map
                .frame(height: 255).clipShape(RoundedRectangle(cornerRadius: 20))
                .allowsHitTesting(false)
                .overlay(alignment: .topLeading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: frame.date).bold()
                        Text(verbatim: frame.evidence).font(.caption.monospacedDigit())
                    }
                    .padding(9).background(.black.opacity(0.81), in: RoundedRectangle(cornerRadius: 10))
                    .padding(10).allowsHitTesting(false)
                }
                .overlay(alignment: .bottomTrailing) {
                    if !motion.reduceMotion {
                        Button(action: replay) {
                            Image(systemName: "arrow.counterclockwise").frame(width: 44, height: 44)
                                .background(.black.opacity(0.82), in: Circle()).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).padding(8).accessibilityLabel(YearInReviewL10n.replay.text)
                    }
                }

            ReviewPanel {
                ReviewMetric(label: .spots, value: frame.spots)
                ReviewMetric(label: .visits, value: frame.visits)
            }
            .reviewBeat(from: 0.25).allowsHitTesting(false)
            if let spot = data.farthestSpot {
                ReviewPanel {
                    Text(YearInReviewL10n.farthest.text).font(.headline)
                    Text(verbatim: spot.name).font(.title3.bold())
                    Text(YearInReviewL10n.distance(km: motion.value(spot.distanceKm, from: 5.6)))
                }
                .reviewBeat(from: 5.6).allowsHitTesting(false)
            }
        }
    }

    private nonisolated static let firstArrival = 0.55
    private nonisolated static let lastArrival = 5.4

    nonisolated static let bounceDuration: TimeInterval = 0.27 + 0.42

    nonisolated static func pinAnimationEnd(count: Int) -> TimeInterval {
        guard count > 0 else { return 0 }
        return (count == 1 ? firstArrival : lastArrival) + bounceDuration
    }

    fileprivate nonisolated static func arrivalTime(index: Int, totalPins: Int) -> TimeInterval {
        firstArrival + (lastArrival - firstArrival) * Double(index) / Double(max(1, totalPins - 1))
    }

    nonisolated static func revealedPinCount(totalPins: Int, elapsed: TimeInterval, reduceMotion: Bool) -> Int {
        guard totalPins > 0 else { return 0 }
        if reduceMotion || elapsed >= lastArrival { return totalPins }
        guard elapsed >= firstArrival else { return 0 }
        let fraction = (elapsed - firstArrival) / (lastArrival - firstArrival)
        return 1 + Int(fraction * Double(totalPins - 1))
    }

    nonisolated static func syncedTotals(
        revealedCount: Int, pins: [YearInReviewFootprintPin], data: YearInReviewFootprintData
    ) -> (spots: Int, visits: Int) {
        syncedTotals(revealedCount: revealedCount, pinCount: pins.count,
                     weight: pins.prefix(max(0, revealedCount)).reduce(0.0) { $0 + Double($1.visitCount) },
                     totalWeight: pins.reduce(0.0) { $0 + Double($1.visitCount) }, data: data)
    }

    private nonisolated static func syncedTotals(
        revealedCount: Int, pinCount: Int, weight: Double, totalWeight: Double, data: YearInReviewFootprintData
    ) -> (spots: Int, visits: Int) {
        guard revealedCount > 0, pinCount > 0 else { return (0, 0) }
        guard revealedCount < pinCount else { return (data.uniqueSpotCount, data.totalVisitCount) }
        let fraction = Double(revealedCount) / Double(pinCount)
        let spots = max(1, min(data.uniqueSpotCount, Int((fraction * Double(data.uniqueSpotCount)).rounded())))
        let visitFraction = totalWeight > 0 ? weight / totalWeight : fraction
        let visits = Int((visitFraction * Double(data.totalVisitCount)).rounded())
        return (spots, max(spots, min(data.totalVisitCount, visits)))
    }

    /// Pick once for the full timeline so a pin stays visible after it first appears.
    nonisolated static func displayedPins(
        from source: [YearInReviewFootprintPin], farthestSpot: YearInReviewFarthestSpot?, limit: Int = 120
    ) -> [YearInReviewFootprintPin] {
        guard limit > 0 else { return [] }
        // Swift's stable sort retains the model's tie order for places first visited on the same day.
        let pins = source.sorted { $0.firstVisitDate < $1.firstVisitDate }
        guard pins.count > limit else { return pins }

        var selected: Set<String> = []
        if let farthestSpot, let pin = pins.first(where: {
            $0.name == farthestSpot.name && $0.latitude == farthestSpot.latitude && $0.longitude == farthestSpot.longitude
        }) {
            selected.insert(pin.id)
        }

        let ranked = pins.sorted {
            $0.visitCount == $1.visitCount ? $0.id < $1.id : $0.visitCount > $1.visitCount
        }
        // Reserve most of the budget for the progression and geographic spread.
        let frequentCount = min(limit - selected.count, max(3, limit / 4))
        selected.formUnion(ranked.filter { !selected.contains($0.id) }.prefix(frequentCount).map(\.id))

        func sample(_ candidates: [YearInReviewFootprintPin], count: Int) {
            let count = min(count, candidates.count, limit - selected.count)
            guard count > 0 else { return }
            for index in 0..<count {
                let offset = (2 * index + 1) * candidates.count / (2 * count)
                selected.insert(candidates[offset].id)
            }
        }

        // First visits drive the animation. Recurring visits to an already
        // displayed place do not reveal a new annotation.
        let byMonth = Dictionary(grouping: pins, by: \.firstVisitMonth)
        let monthQuota = min(4, (limit - selected.count) / byMonth.count)
        for month in byMonth.keys.sorted() {
            let monthlyPins = byMonth[month, default: []]
            let newPins = monthlyPins.filter { !selected.contains($0.id) }
            let visibleCount = monthlyPins.count - newPins.count
            sample(newPins, count: max(0, monthQuota - visibleCount))
        }
        let remaining = pins.filter { !selected.contains($0.id) }.sorted {
            $0.latitude == $1.latitude ? $0.id < $1.id : $0.latitude < $1.latitude
        }
        sample(remaining, count: limit - selected.count)
        return pins.filter { selected.contains($0.id) }
    }

    /// Use the shorter longitude arc, including trips that crossed the date line.
    private static func camera(for pins: [YearInReviewFootprintPin]) -> MapCameraPosition {
        let latitudes = pins.map(\.latitude)
        let longitudes = pins.map(\.longitude).sorted()
        guard let south = latitudes.min(), let north = latitudes.max(), let first = longitudes.first,
              let last = longitudes.last else { return .automatic }
        var gap = first + 360 - last
        var start = first
        for (a, b) in zip(longitudes, longitudes.dropFirst()) where b - a > gap {
            gap = b - a
            start = b
        }
        let arc = 360 - gap
        var center = start + arc / 2
        if center > 180 { center -= 360 }
        return .region(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: (south + north) / 2, longitude: center),
            span: MKCoordinateSpan(latitudeDelta: min(180, max(0.035, (north - south) * 1.45)),
                                   longitudeDelta: min(360, max(0.035, arc * 1.4)))
        ))
    }
}

/// The camera is fixed. Project the sampled places when its viewport changes so playback
/// never asks MapKit to lay out a hundred native annotations on every animation frame.
private struct FootprintPinMap: View {
    let camera: MapCameraPosition
    struct Pin {
        let name: String
        let coordinate: CLLocationCoordinate2D
        let color: Color
        let arrival: TimeInterval
    }
    let pins: [Pin]
    @State private var positions: [CGPoint?] = []

    init(camera: MapCameraPosition, pins: [YearInReviewFootprintPin]) {
        self.camera = camera
        self.pins = pins.enumerated().map { index, pin in
            Pin(name: pin.name, coordinate: CLLocationCoordinate2D(latitude: pin.latitude, longitude: pin.longitude),
                color: Color(hex: pin.primaryTagColorHex ?? "") ?? .mint,
                arrival: YearInReviewFootprintMapSlideView.arrivalTime(index: index, totalPins: pins.count))
        }
    }

    var body: some View {
        MapReader { proxy in
            Map(initialPosition: camera, interactionModes: []) {}
                .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
                .onMapCameraChange { updatePositions(using: proxy) }
                .onGeometryChange(for: CGSize.self) { $0.size } action: { _ in updatePositions(using: proxy) }
                .overlay {
                    let layer = FootprintPinLayer(pins: pins, positions: positions)
                    ReviewMotionReader { motion in
                        let end = YearInReviewFootprintMapSlideView.pinAnimationEnd(count: pins.count)
                        layer.environment(\.reviewMotion, YearInReviewMotion(elapsed: min(end, motion.elapsed), reduceMotion: motion.reduceMotion))
                    }
                }
        }
    }

    private func updatePositions(using proxy: MapProxy) {
        positions = pins.map { pin in
            proxy.convert(pin.coordinate, to: .local)
        }
    }
}

private struct FootprintPinLayer: View {
    let pins: [FootprintPinMap.Pin]
    let positions: [CGPoint?]
    @Environment(\.reviewMotion) private var motion

    var body: some View {
        let count = YearInReviewFootprintMapSlideView.revealedPinCount(
            totalPins: pins.count, elapsed: motion.elapsed, reduceMotion: motion.reduceMotion
        )
        ZStack(alignment: .topLeading) {
            ForEach(positions.indices.prefix(count), id: \.self) { index in
                if let point = positions[index] {
                    let pin = pins[index]
                    let end = YearInReviewFootprintMapSlideView.bounceDuration
                    YearInReviewPoppingPinView(color: pin.color, age: motion.reduceMotion ? end : min(end, motion.elapsed - pin.arrival))
                        .equatable()
                        .position(point)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(verbatim: pin.name))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct YearInReviewPoppingPinView: View, Equatable {
    let color: Color
    let age: TimeInterval

    var body: some View {
        let rise = YearInReviewMotion.progress(elapsed: age, delay: 0, duration: 0.17, reduceMotion: false)
        let land = YearInReviewMotion.progress(elapsed: age, delay: 0.17, duration: 0.28, reduceMotion: false)
        let pulse = YearInReviewMotion.progress(elapsed: age, delay: 0.27, duration: 0.42, reduceMotion: false)
        ZStack {
            if age >= 0.27 && pulse < 1 {
                Circle().stroke(.white.opacity(0.65 * (1 - pulse)), lineWidth: 1.5)
                    .scaleEffect(1 + 1.5 * pulse)
            }
            Circle().fill(color).overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                .shadow(color: .black.opacity(0.55), radius: 2)
                .scaleEffect(0.01 + 1.34 * rise - 0.35 * land)
                .offset(y: 10 - 18 * rise + 8 * land)
        }
        .frame(width: 14, height: 14)
    }
}
