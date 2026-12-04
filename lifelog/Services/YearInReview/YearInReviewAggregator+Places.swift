import CoreLocation
import Foundation

nonisolated extension YearInReviewAggregator {
    struct ReviewPlaces {
        let footprint: YearInReviewFootprintData
        let home: YearInReviewHomePlacesData
        let shareSafeTopPlaceName: String?
    }

    private struct Place {
        let id: String
        let name: String
        let latitude: Double
        let longitude: Double
        let firstDate: Date
        let firstMonth: Int
        var lastDate: Date
        var hasAddressDerivedName = false
        var tagsByDay: [Date: Set<String>] = [:]
        var visitMonths: Set<Int> = []
        var tagCounts: [String: Int] = [:]

        var visitCount: Int { tagsByDay.count }

        mutating func record(day: Date, month: Int, tags: [String], hasAddressDerivedName: Bool) {
            lastDate = day
            self.hasAddressDerivedName = self.hasAddressDerivedName || hasAddressDerivedName
            if tagsByDay[day] == nil {
                tagsByDay[day] = []
                visitMonths.insert(month)
            }
            for tag in tags where tagsByDay[day, default: []].insert(tag).inserted {
                tagCounts[tag, default: 0] += 1
            }
        }

        var dominantTag: String? {
            tagCounts.keys.min {
                let left = tagCounts[$0, default: 0]
                let right = tagCounts[$1, default: 0]
                return left == right ? $0 < $1 : left > right
            }
        }

        static func ranksBefore(_ lhs: Self, _ rhs: Self) -> Bool {
            if lhs.visitCount != rhs.visitCount { return lhs.visitCount > rhs.visitCount }
            if lhs.lastDate != rhs.lastDate { return lhs.lastDate > rhs.lastDate }
            if lhs.name != rhs.name { return lhs.name < rhs.name }
            return lhs.id < rhs.id
        }
    }

    static func placeStatistics(
        _ diaries: [ReviewDiary], definitions: [LocationVisitTagDefinition], period: YearInReviewPeriod
    ) -> ReviewPlaces? {
        let calendar = period.calendar
        var places: [String: Place] = [:]
        let definitionsByKey = Dictionary(definitions.map { (DiaryVisitTagNormalizer.key(for: $0.name), $0) },
                                          uniquingKeysWith: { first, second in first.sortOrder <= second.sortOrder ? first : second })
        var names: [String: String] = definitionsByKey.mapValues(\.name)

        // Diary records arrive sorted by day. Keep the first real coordinate
        // for the pin and use the rounded coordinate only for identity (§4.4.2).
        for diary in diaries {
            if _Concurrency.Task.isCancelled { return nil }
            for location in diary.entry.locations {
                guard CLLocationCoordinate2DIsValid(location.coordinate) else { continue }
                let name = location.name.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { continue }
                let lat = Int((location.latitude * 1000).rounded())
                let lon = Int((location.longitude * 1000).rounded())
                let id = "\(name.lowercased())|\(lat)|\(lon)"
                let tags = location.visitTags.compactMap { tag -> String? in
                    let key = DiaryVisitTagNormalizer.key(for: tag)
                    guard !key.isEmpty else { return nil }
                    if names[key] == nil { names[key] = tag.trimmingCharacters(in: .whitespacesAndNewlines) }
                    return key
                }
                places[id, default: Place(
                    id: id, name: name, latitude: location.latitude, longitude: location.longitude,
                    firstDate: diary.day, firstMonth: diary.month, lastDate: diary.day
                )].record(day: diary.day, month: diary.month, tags: tags,
                          hasAddressDerivedName: isAddressDerived(name: name, address: location.address))
            }
        }
        guard !places.isEmpty else { return nil }

        let ranked = places.values.sorted(by: Place.ranksBefore)
        let dominantTags = ranked.reduce(into: [String: String]()) { result, place in
            result[place.id] = place.dominantTag
        }
        var monthlyCounts = Array(repeating: 0, count: 12)
        let pins = ranked.map { place in
            let tag = dominantTags[place.id]
            monthlyCounts[place.firstMonth - 1] += 1
            return YearInReviewFootprintPin(
                id: place.id, name: place.name, latitude: place.latitude, longitude: place.longitude,
                firstVisitMonth: place.firstMonth, firstVisitDate: place.firstDate,
                visitMonths: place.visitMonths.sorted(),
                visitCount: place.visitCount, primaryTagName: tag.flatMap { names[$0] },
                primaryTagColorHex: tag.flatMap { definitionsByKey[$0]?.colorHex }
            )
        }.sorted {
            if $0.firstVisitDate != $1.firstVisitDate { return $0.firstVisitDate < $1.firstVisitDate }
            if $0.visitCount != $1.visitCount { return $0.visitCount > $1.visitCount }
            if $0.name != $1.name { return $0.name < $1.name }
            return $0.id < $1.id
        }
        let counts = ranked.reduce(into: [String: Int]()) { result, place in
            for (tag, count) in place.tagCounts { result[tag, default: 0] += count }
        }
        let visitTags: [YearInReviewRankedVisitTag] = counts.map { key, count in
            let name = names[key] ?? key
            let color = definitionsByKey[key]?.colorHex
            return YearInReviewRankedVisitTag(name: name, count: count, colorHex: color)
        }
        let rankedTags = visitTags.sorted { lhs, rhs in
            if lhs.count != rhs.count { return lhs.count > rhs.count }
            return lhs.name < rhs.name
        }
        for index in 1..<monthlyCounts.count {
            monthlyCounts[index] += monthlyCounts[index - 1]
        }
        let footprint = YearInReviewFootprintData(
            uniqueSpotCount: ranked.count, totalVisitCount: ranked.reduce(0) { $0 + $1.visitCount },
            monthlyPins: pins,
            monthlyCumulativeCounts: monthlyCounts,
            farthestSpot: farthestSpot(from: ranked),
            finalMonth: min(max(calendar.component(.month, from: period.end), 1), 12)
        )
        let home = YearInReviewHomePlacesData(
            topPlaces: ranked.prefix(3).map { place in
                let tag = dominantTags[place.id]
                return YearInReviewRankedPlace(
                    id: place.id, name: place.name, visitCount: place.visitCount, dominantTagName: tag.flatMap { names[$0] },
                    dominantTagColorHex: tag.flatMap { definitionsByKey[$0]?.colorHex },
                    latitude: place.latitude, longitude: place.longitude
                )
            },
            topVisitTags: Array(rankedTags.prefix(5))
        )
        let shareSafeTopPlaceName = ranked.first?.hasAddressDerivedName == false ? ranked.first?.name : nil
        return ReviewPlaces(footprint: footprint, home: home, shareSafeTopPlaceName: shareSafeTopPlaceName)
    }

    private static func isAddressDerived(name: String, address: String?) -> Bool {
        func normalized(_ value: String) -> String {
            value.split(whereSeparator: \.isWhitespace).joined(separator: " ").lowercased()
        }
        guard let address else { return false }
        let normalizedAddress = normalized(address)
        guard !normalizedAddress.isEmpty else { return false }
        let normalizedName = normalized(name)
        // Equality is covered by containment. A shorter street suffix also
        // needs a digit so a named POI at the end of an address remains shareable.
        return normalizedName.contains(normalizedAddress)
            || (normalizedAddress.hasSuffix(normalizedName) && name.unicodeScalars.contains(where: CharacterSet.decimalDigits.contains))
    }

    private static func farthestSpot(from ranked: [Place]) -> YearInReviewFarthestSpot? {
        guard ranked.count >= 2, let mostVisited = ranked.first else { return nil }
        let base = mostVisited.visitCount > 1
            ? CLLocation(latitude: mostVisited.latitude, longitude: mostVisited.longitude)
            : CLLocation(latitude: median(ranked.map(\.latitude)), longitude: longitudeMedian(ranked.map(\.longitude)))
        var farthest: YearInReviewFarthestSpot?
        for place in ranked {
            let location = CLLocation(latitude: place.latitude, longitude: place.longitude)
            let distance = base.distance(from: location) / 1000
            guard distance >= 1, distance > (farthest?.distanceKm ?? 0) else { continue }
            farthest = YearInReviewFarthestSpot(name: place.name, distanceKm: distance, visitDate: place.firstDate,
                                                latitude: place.latitude, longitude: place.longitude)
        }
        return farthest
    }

    private static func median(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        return (sorted[(sorted.count - 1) / 2] + sorted[sorted.count / 2]) / 2
    }

    private static func longitudeMedian(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        // Cut the circle at the largest gap and take the median on the remaining arc.
        var largestGap = sorted[0] + 360 - sorted[sorted.count - 1]
        var arcStart = sorted[0]
        for (left, right) in zip(sorted, sorted.dropFirst()) where right - left > largestGap {
            largestGap = right - left
            arcStart = right
        }
        let midpoint = median(sorted.map { $0 < arcStart ? $0 + 360 : $0 })
        return midpoint > 180 ? midpoint - 360 : midpoint
    }
}
