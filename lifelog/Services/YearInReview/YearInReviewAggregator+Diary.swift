import Foundation

nonisolated extension YearInReviewAggregator {
    struct ReviewMedia {
        let path: String
        let isVideo: Bool
    }

    struct ReviewDiary {
        let entry: DiaryEntry
        let day: Date
        let month: Int
        let trimmedText: String
        let characterCount: Int
        let media: [ReviewMedia]
        let photoCount: Int

        init(entry: DiaryEntry, day: Date, calendar: Calendar) {
            self.entry = entry
            self.day = day
            month = calendar.component(.month, from: day)
            trimmedText = entry.text.trimmingCharacters(in: .whitespacesAndNewlines)
            characterCount = trimmedText.count
            media = DiaryMediaCollection.allPaths(in: entry).filter { !$0.isEmpty }.map {
                ReviewMedia(path: $0, isVideo: DiaryPhotoFiles.isVideo(at: $0))
            }
            photoCount = media.count { !$0.isVideo }
        }

        var preferredMedia: ReviewMedia? {
            media.first { !$0.isVideo } ?? media.first
        }

        var favoriteMedia: ReviewMedia? {
            guard let favorite = media.first(where: { $0.path == entry.favoritePhotoPath }) else { return nil }
            return favorite.isVideo ? preferredMedia : favorite
        }

        static func earlier(_ lhs: Self, _ rhs: Self) -> Bool {
            if lhs.day != rhs.day { return lhs.day < rhs.day }
            if lhs.entry.date != rhs.entry.date { return lhs.entry.date < rhs.entry.date }
            return lhs.entry.id.uuidString < rhs.entry.id.uuidString
        }
    }

    static func diaryStatistics(
        _ diaries: [ReviewDiary], tags: [EmotionTag], localizedNames: [UUID: String], days: [Date]
    ) -> YearInReviewDiaryData? {
        guard !diaries.isEmpty else { return nil }
        let writtenDays = Set(diaries.map(\.day))
        var longest = 0
        var streak = 0
        for day in days {
            streak = writtenDays.contains(day) ? streak + 1 : 0
            longest = max(longest, streak)
        }
        let longestEntry = diaries.max {
            if $0.characterCount != $1.characterCount { return $0.characterCount < $1.characterCount }
            return ReviewDiary.earlier($0, $1)
        }
        let matchers = tags.compactMap { tag -> (tag: EmotionTag, expression: NSRegularExpression)? in
            DiaryEmotionHashtag.compiledExpression(for: tag.hashTag).map { (tag, $0) }
        }
        var tagCounts = Array(repeating: 0, count: matchers.count)
        if !matchers.isEmpty {
            for diary in diaries {
                if _Concurrency.Task.isCancelled { break }
                let text = diary.entry.text
                let range = NSRange(text.startIndex..., in: text)
                for (index, matcher) in matchers.enumerated() where matcher.expression.firstMatch(in: text, range: range) != nil {
                    tagCounts[index] += 1
                }
            }
        }
        let topTags = zip(matchers, tagCounts).compactMap { matcher, count -> YearInReviewEmotionTagCount? in
            guard count > 0 else { return nil }
            let tag = matcher.tag
            return YearInReviewEmotionTagCount(
                id: tag.id, emoji: tag.emoji, name: tag.name,
                localizedName: localizedNames[tag.id] ?? tag.name, count: count
            )
        }.sorted {
            if $0.count != $1.count { return $0.count > $1.count }
            if $0.name != $1.name { return $0.name < $1.name }
            return $0.id.uuidString < $1.id.uuidString
        }
        return YearInReviewDiaryData(
            entriesCount: diaries.count, uniqueDaysWritten: writtenDays.count, longestWritingStreak: longest,
            totalCharacters: diaries.reduce(0) { $0 + $1.characterCount },
            longestEntryDay: longestEntry.flatMap {
                $0.characterCount > 0 ? YearInReviewLongestDiaryDay(date: $0.day, characterCount: $0.characterCount) : nil
            },
            topEmotionTags: Array(topTags.prefix(3))
        )
    }

    static func moodStatistics(_ diaries: [ReviewDiary]) -> YearInReviewMoodData? {
        let scored = diaries.filter { $0.entry.mood != nil || $0.entry.conditionScore != nil }
        guard !scored.isEmpty else { return nil }
        let byMonth = Dictionary(grouping: scored, by: \.month)
        let brightest = scored.max {
            let a = brightnessRank($0)
            let b = brightnessRank($1)
            return a == b ? ReviewDiary.earlier($0, $1) : a < b
        }
        return YearInReviewMoodData(
            monthlyAverages: (1...12).map { month in
                let entries = byMonth[month] ?? []
                return YearInReviewMonthlyMood(
                    month: month,
                    averageMood: average(entries.compactMap { $0.entry.mood.map { Double($0.rawValue) } }),
                    averageCondition: average(entries.compactMap { $0.entry.conditionScore.map(Double.init) }),
                    entryCount: entries.count
                )
            },
            overallAverageMood: average(scored.compactMap { $0.entry.mood.map { Double($0.rawValue) } }),
            overallAverageCondition: average(scored.compactMap { $0.entry.conditionScore.map(Double.init) }),
            brightestDay: brightest.map {
                YearInReviewBrightestDay(
                    date: $0.day, mood: $0.entry.mood, conditionScore: $0.entry.conditionScore,
                    photoPath: $0.preferredMedia?.path, isVideo: $0.preferredMedia?.isVideo ?? false,
                    locationNames: locationNames(in: [$0])
                )
            }
        )
    }

    private static func brightnessRank(_ diary: ReviewDiary) -> (Int, Int, Int, Int, Int) {
        let mood = diary.entry.mood?.rawValue ?? 0
        let condition = diary.entry.conditionScore ?? 0
        let isPerfect = diary.entry.mood == .veryHigh && condition == 5
        return (isPerfect ? 1 : 0, mood + condition, diary.photoCount > 0 ? 1 : 0, diary.photoCount, diary.characterCount)
    }

    static func filmRollStatistics(_ diaries: [ReviewDiary]) -> (
        data: YearInReviewPhotoFilmRollData?, representative: ReviewMedia?, photoCandidates: [YearInReviewSharePhotoCandidate]
    ) {
        let totalMedia = diaries.reduce(0) { $0 + $1.media.count }
        guard totalMedia > 0 else { return (nil, nil, []) }
        let totalPhotos = diaries.reduce(0) { $0 + $1.photoCount }
        let byMonth = Dictionary(grouping: diaries, by: \.month)
        let months = (1...12).map { month in
            let entries = byMonth[month] ?? []
            let sample = representativeMedia(in: entries)
            let fallbackMood = average(entries.compactMap { $0.entry.mood.map { Double($0.rawValue) } })
                .flatMap { MoodLevel(rawValue: Int($0.rounded())) }
            return YearInReviewPhotoMonthTile(
                month: month, representativeMediaPath: sample?.media.path, isVideo: sample?.media.isVideo ?? false,
                mediaCount: entries.reduce(0) { $0 + $1.media.count }, fallbackMood: sample == nil ? fallbackMood : nil,
                sampleDate: sample?.diary.day
            )
        }
        let photoDiaries = diaries.filter { $0.photoCount > 0 }
        let representative = representativeMedia(in: photoDiaries.isEmpty ? diaries : photoDiaries)
        return (YearInReviewPhotoFilmRollData(
            totalMediaCount: totalMedia, totalPhotoCount: totalPhotos, totalVideoCount: totalMedia - totalPhotos, months: months
        ), representative?.media, sharePhotoCandidates(in: photoDiaries, representative: representative, months: months))
    }

    private static func sharePhotoCandidates(
        in diaries: [ReviewDiary], representative: (diary: ReviewDiary, media: ReviewMedia)?, months: [YearInReviewPhotoMonthTile]
    ) -> [YearInReviewSharePhotoCandidate] {
        let limit = 24
        var candidates: [YearInReviewSharePhotoCandidate] = []
        var seenPaths: Set<String> = []
        func append(path: String, date: Date, month: Int) {
            if seenPaths.insert(path).inserted {
                candidates.append(YearInReviewSharePhotoCandidate(path: path, date: date, month: month))
            }
        }

        if let representative, !representative.media.isVideo {
            append(path: representative.media.path, date: representative.diary.day, month: representative.diary.month)
        }
        for tile in months where !tile.isVideo {
            guard let path = tile.representativeMediaPath, let date = tile.sampleDate else { continue }
            append(path: path, date: date, month: tile.month)
        }

        let rankedDiaries = diaries.sorted {
            let leftMood = $0.entry.mood?.rawValue ?? 0
            let rightMood = $1.entry.mood?.rawValue ?? 0
            return leftMood == rightMood ? ReviewDiary.earlier($1, $0) : leftMood > rightMood
        }
        for diary in rankedDiaries {
            for media in diary.media where !media.isVideo {
                append(path: media.path, date: diary.day, month: diary.month)
                if candidates.count == limit { return candidates }
            }
        }
        return candidates
    }

    private static func representativeMedia(in diaries: [ReviewDiary]) -> (diary: ReviewDiary, media: ReviewMedia)? {
        let candidates = diaries.filter { !$0.media.isEmpty }
        let favorites = candidates.filter { $0.favoriteMedia != nil }
        let scored = candidates.filter { $0.entry.mood != nil }
        if let favorite = favorites.max(by: lessPreferredMood), let media = favorite.favoriteMedia {
            return (favorite, media)
        }
        if let bestMood = scored.max(by: lessPreferredMood), let media = bestMood.preferredMedia {
            return (bestMood, media)
        }
        let mostPhotos = candidates.max {
            let left = photoRank($0)
            let right = photoRank($1)
            return left == right ? ReviewDiary.earlier($0, $1) : left < right
        }
        guard let mostPhotos, let media = mostPhotos.preferredMedia else { return nil }
        return (mostPhotos, media)
    }

    private static func lessPreferredMood(_ lhs: ReviewDiary, _ rhs: ReviewDiary) -> Bool {
        let a = (lhs.entry.mood?.rawValue ?? 0, lhs.entry.conditionScore ?? 0)
        let b = (rhs.entry.mood?.rawValue ?? 0, rhs.entry.conditionScore ?? 0)
        if a != b { return a < b }
        let left = photoRank(lhs)
        let right = photoRank(rhs)
        return left == right ? ReviewDiary.earlier(lhs, rhs) : left < right
    }

    private static func photoRank(_ diary: ReviewDiary) -> (Int, Int) {
        // When an entry has only movies, use the movie count as its fallback.
        (diary.photoCount, diary.photoCount == 0 ? diary.media.count : 0)
    }

    static func locationNames(in diaries: [ReviewDiary]) -> [String] {
        var seen: Set<String> = []
        return diaries.flatMap { $0.entry.locations }.compactMap { location in
            let name = location.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return !name.isEmpty && seen.insert(name.lowercased()).inserted ? name : nil
        }
    }
}
