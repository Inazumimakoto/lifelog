import Foundation

#if DEBUG && targetEnvironment(simulator)
/// Historical, local-only examples for all Year in Review slides.
struct SimulatorYearInReviewDemoFixtures {
    struct Snapshot {
        var events: [CalendarEvent] = []
        var tasks: [Task] = []
        var habits: [Habit] = []
        var habitRecords: [HabitRecord] = []
        var diaries: [DiaryEntry] = []
        var photos: [SimulatorYearInReviewDemoPhoto] = []
        var health: [HealthSummary] = []
        var letters: [Letter] = []
        var anniversaries: [Anniversary] = []
    }

    enum RecordKind: Int {
        case event, task, habit, habitRecord, diary, location, health, sleepStage, letter, anniversary
    }

    let calendar: Calendar
    let today: Date
    let year: Int

    init(today: Date, calendar: Calendar = .current) {
        let civilCalendar = YearInReviewPeriod.civilCalendar(from: calendar)
        self.calendar = civilCalendar
        self.today = civilCalendar.startOfDay(for: today)
        year = civilCalendar.component(.year, from: today)
    }

    func snapshot(includePreviousYear: Bool) -> Snapshot {
        let historicalCutoff = addingDays(-7, to: today)
        var result = Snapshot()
        result.events = events(through: historicalCutoff)
        result.tasks = tasks(through: historicalCutoff)
        (result.habits, result.habitRecords) = habits()
        (result.diaries, result.photos) = diaryFixtures(through: addingDays(-6, to: today))
        let healthDays = days(from: date(1, 1), through: historicalCutoff)
        result.health = healthDays.map { health(on: $0, year: year) }
        result.letters = letters()
        result.anniversaries = anniversaries()
        if includePreviousYear {
            addPreviousYear(to: &result)
        }
        return result
    }

    func date(_ month: Int, _ day: Int, year: Int? = nil) -> Date {
        calendar.date(from: DateComponents(year: year ?? self.year, month: month, day: day))!
    }

    func addingDays(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: date)!
    }

    /// A minute can be negative to place a bedtime on the previous evening.
    func time(_ minute: Int, on day: Date) -> Date {
        let civilDay = minute < 0 ? addingDays(-1, to: day) : day
        let minuteOfDay = (minute + 1440) % 1440
        return calendar.date(bySettingHour: minuteOfDay / 60, minute: minuteOfDay % 60, second: 0, of: civilDay)!
    }

    func dayNumber(_ day: Date) -> Int {
        calendar.ordinality(of: .day, in: .year, for: day)!
    }

    func identifier(_ kind: RecordKind, _ index: Int, year: Int? = nil) -> UUID {
        UUID(uuidString: String(format: "DE8%d0000-%04X-4000-8000-%012d", kind.rawValue, year ?? self.year, index))!
    }

    /// Stable between launches, with independent values for steps, sleep, and habits.
    func sample(_ index: Int, salt: Int, count: Int) -> Int {
        var value = (UInt64(index) << 32) | UInt64(salt)
        value ^= value >> 30
        value = value &* 0xbf58476d1ce4e5b9
        value ^= value >> 27
        value = value &* 0x94d049bb133111eb
        value ^= value >> 31
        return Int(value % UInt64(count))
    }

    func stretchHabitID(year: Int) -> UUID { identifier(.habit, 1, year: year) }

    private func days(from first: Date, through last: Date) -> [Date] {
        var day = first
        var dates: [Date] = []
        while day <= last {
            dates.append(day)
            day = addingDays(1, to: day)
        }
        return dates
    }

    private var busyWorkweek: [Date] {
        let midpoint = date(10, 15)
        let offset = (calendar.component(.weekday, from: midpoint) + 5) % 7
        let monday = addingDays(-offset, to: midpoint)
        return (0..<5).map { addingDays($0, to: monday) }
    }

    /// Covers both supported week starts, so routine entries don't dilute the October highlight.
    private func busyWeekWindow(for workdays: [Date]) -> ClosedRange<Date> {
        addingDays(-1, to: workdays[0])...addingDays(2, to: workdays[4])
    }

    private static let eventMenus: [(category: String, titles: [String])] = [
        ("仕事", ["デザインレビュー", "ユーザーインタビュー", "制作チームの振り返り", "展示会の打ち合わせ", "企画書の読み合わせ", "撮影スタッフと下見"]),
        ("趣味", ["フィルム写真の現像", "ランニングクラブの練習", "陶芸教室", "友人とレコード屋", "近所の映画館へ", "ギャラリー巡り"]),
        ("旅行", ["新幹線で移動", "朝市を見に行く", "宿のチェックイン", "港の遊歩道を散歩", "ローカル線で日帰り", "旅先の喫茶店へ"]),
        ("プライベート", ["家族と夕ごはん", "歯科の定期検診", "友人の誕生日ランチ", "美容院", "母と買い物", "近所のパン屋で朝食"]),
        ("勉強", ["英会話レッスン", "図書館で資料集め", "写真のワークショップ", "読書会", "自主勉強会", "ポートフォリオ講座"])
    ]

    private func events(through cutoff: Date) -> [CalendarEvent] {
        let busyDays = busyWorkweek
        let busyWindow = busyWeekWindow(for: busyDays)
        var events: [CalendarEvent] = []
        for month in 1...11 {
            for (slot, day) in [2, 4, 7, 10, 13, 16, 19, 22, 25, 28].enumerated() {
                let eventDay = date(month, day)
                guard eventDay <= cutoff, !busyWindow.contains(eventDay) else { continue }
                let menu = Self.eventMenus[(slot + month) % Self.eventMenus.count]
                let title = menu.titles[(month + slot / 2) % menu.titles.count]
                let start = time([540, 630, 780, 870, 1110][(slot + month * 2) % 5], on: eventDay)
                let duration = [45, 60, 75, 90, 120][sample(dayNumber(eventDay), salt: 1, count: 5)]
                events.append(CalendarEvent(id: identifier(.event, dayNumber(eventDay)), title: title,
                                            startDate: start, endDate: start.addingTimeInterval(Double(duration * 60)),
                                            calendarName: menu.category))
            }
        }

        for (slot, outing) in [
            (1, 3, 1, "金沢の冬休み"), (5, 16, 2, "箱根で一泊"),
            (8, 16, 3, "台北旅行"), (11, 3, 2, "秋の京都")
        ].enumerated() {
            let start = date(outing.0, outing.1)
            let end = addingDays(outing.2, to: start)
            guard end <= addingDays(1, to: cutoff) else { continue }
            events.append(CalendarEvent(id: identifier(.event, 400 + slot), title: outing.3,
                                        startDate: start, endDate: end, calendarName: "旅行", isAllDay: true,
                                        dateOnlyTimeZoneIdentifier: calendar.timeZone.identifier))
        }

        for (index, series) in [
            (1, 6, 2, 600, "チーム定例", "仕事"),
            (3, 9, 4, 1140, "ジム・ランニング練習", "趣味")
        ].enumerated() {
            let end = date(series.1, 28)
            guard end <= cutoff else { continue }
            let first = days(from: date(series.0, 1), through: date(series.0, 7)).first {
                calendar.component(.weekday, from: $0) == series.2
            }!
            let start = time(series.3, on: first)
            let recurrence = EventRecurrenceRule(frequency: .weekly, weekdays: [series.2],
                                                 until: end, timeZoneIdentifier: calendar.timeZone.identifier)
            events.append(CalendarEvent(id: identifier(.event, 410 + index), title: series.4,
                                        startDate: start, endDate: start.addingTimeInterval(3600),
                                        calendarName: series.5, recurrenceRule: recurrence))
        }

        let busiest: [[(String, Int, Int, String)]] = [
            [("進行チームのキックオフ", 540, 90, "仕事"), ("展示会場レイアウト確認", 780, 120, "仕事")],
            [("印刷所で色校正", 540, 120, "仕事"), ("登壇者との事前打ち合わせ", 780, 90, "仕事"), ("英会話レッスン", 1140, 60, "勉強")],
            [("会場で設営・搬入", 540, 150, "仕事"), ("受付と音響のリハーサル", 780, 120, "仕事"), ("友人とラーメン", 1140, 60, "プライベート")],
            [("合同展示・初日", 600, 150, "仕事"), ("来場者とギャラリーツアー", 900, 120, "趣味")],
            [("会場の撤収と片付け", 780, 120, "仕事"), ("制作チームの打ち上げ", 1110, 120, "プライベート")]
        ]
        for (weekday, eventDay) in busyDays.enumerated() where eventDay <= cutoff {
            for (slot, event) in busiest[weekday].enumerated() {
                let start = time(event.1, on: eventDay)
                events.append(CalendarEvent(id: identifier(.event, 500 + weekday * 10 + slot), title: event.0,
                                            startDate: start, endDate: start.addingTimeInterval(Double(event.2 * 60)),
                                            calendarName: event.3))
            }
        }
        return events
    }

    private static let taskMenus = [
        ["請求書を提出", "読み終えた本を返却", "写真を現像に出す", "窓辺の鉢を植え替える", "ジムの予約を入れる", "今月の予算を見直す", "英語の例文を復習", "日用品を補充"],
        ["企画書の赤入れ", "旅行の切符を取る", "机の引き出しを整理", "友人に写真を送る", "靴の修理を受け取る", "サブスクを見直す", "勉強会の資料を読む", "冷凍庫の作り置き"],
        ["振込を確認", "旅の持ち物をそろえる", "展示の案内を送る", "読みたい本を予約", "イヤホンの掃除", "レシートを整理", "レッスンの予習", "ランニングシューズを洗う"]
    ]

    private func completedTask(id: Int, title: String, on day: Date, year: Int, highPriority: Bool) -> Task {
        let late = id % 8 == 2
        return Task(id: identifier(.task, id, year: year), title: title,
                    startDate: addingDays(-2, to: day), endDate: late ? addingDays(-1, to: day) : day,
                    priority: highPriority ? .high : (id.isMultiple(of: 3) ? .low : .medium),
                    isCompleted: true, completedAt: time(1050 + id % 75, on: day),
                    dateOnlyTimeZoneIdentifier: calendar.timeZone.identifier)
    }

    private func tasks(through cutoff: Date) -> [Task] {
        let busyDays = busyWorkweek
        let busyWindow = busyWeekWindow(for: busyDays)
        var tasks: [Task] = []
        for month in 1...11 {
            for (slot, day) in [3, 6, 10, 13, 17, 21, 24, 27].enumerated() {
                let usualDay = date(month, day)
                let completionDay = busyWindow.contains(usualDay) ? date(10, 28 + slot % 3) : usualDay
                guard completionDay <= cutoff else { continue }
                let title = Self.taskMenus[(month + slot / 3) % Self.taskMenus.count][slot]
                tasks.append(completedTask(id: month * 10 + slot, title: title, on: completionDay,
                                           year: year, highPriority: slot == 0 || slot == 4))
            }
        }
        let deadlines = ["展示パネルの原稿を確定", "会場の入館証を手配", "見本誌の受け取り", "登壇資料を提出",
                         "備品のチェック表を共有", "来場者アンケートを集計", "チームにお礼を送る"]
        for (index, title) in deadlines.enumerated() {
            let day = busyDays[min(index * 5 / deadlines.count, 4)]
            if day <= cutoff {
                tasks.append(completedTask(id: 500 + index, title: title, on: day,
                                           year: year, highPriority: index < 3))
            }
        }
        return tasks
    }

    private func habits() -> ([Habit], [HabitRecord]) {
        let habits = [
            Habit(id: stretchHabitID(year: year), title: "朝のストレッチ", iconName: "figure.flexibility",
                  colorHex: "#10B981", schedule: .daily, createdAt: date(1, 1)),
            Habit(id: identifier(.habit, 2), title: "英語リスニング", iconName: "headphones",
                  colorHex: "#6366F1", schedule: .weekdays, createdAt: date(1, 1)),
            Habit(id: identifier(.habit, 3), title: "夜の読書", iconName: "book.closed.fill",
                  colorHex: "#F59E0B", schedule: .custom(days: [.monday, .wednesday, .friday, .sunday]),
                  createdAt: date(1, 1))
        ]
        let perfectDayRates = [46, 49, 57, 61, 56, 39, 47, 41, 51, 60, 54, 47]
        let stretchStreak = date(3, 9)...date(4, 9)
        var streaks = Array(repeating: 0, count: habits.count)
        var records: [HabitRecord] = []
        for day in days(from: date(1, 1), through: today) {
            let number = dayNumber(day)
            let month = calendar.component(.month, from: day)
            let weekday = Weekday(rawValue: calendar.component(.weekday, from: day))
            let scheduled = habits.indices.filter { habits[$0].schedule.isActive(on: day, calendar: calendar) }
            let inStretchStreak = stretchStreak.contains(day)
            let canSkip = scheduled.filter { $0 != 0 || !inStretchStreak }
            let bonus = weekday == .wednesday ? 24 : weekday == .saturday ? 20 : 0
            let roll = sample(number, salt: 10, count: 100)
            var skipped: Set<Int> = []
            if roll >= perfectDayRates[month - 1] + bonus, !canSkip.isEmpty {
                let first = sample(number, salt: 11, count: canSkip.count)
                skipped.insert(canSkip[first])
                if roll >= 96, canSkip.count > 1 {
                    skipped.insert(canSkip[(first + 1) % canSkip.count])
                }
            }
            for index in scheduled {
                let edgeOfStretchStreak = index == 0 && (day == addingDays(-1, to: stretchStreak.lowerBound)
                    || day == addingDays(1, to: stretchStreak.upperBound))
                let protected = index == 0 && inStretchStreak
                let completed = protected || (!edgeOfStretchStreak && !skipped.contains(index) && streaks[index] < 26)
                streaks[index] = completed ? streaks[index] + 1 : 0
                records.append(HabitRecord(id: identifier(.habitRecord, number * 10 + index),
                                           habitID: habits[index].id, date: day, isCompleted: completed))
            }
        }
        return (habits, records)
    }

    private func health(on day: Date, year: Int) -> HealthSummary {
        let number = dayNumber(day)
        let mostWalked = day == date(11, 3)
        let bestSleep = day == date(5, 16)
        let lateNight = calendar.component(.month, from: day) == 9
            && calendar.component(.day, from: day) <= 7
            && calendar.component(.weekday, from: day) == Weekday.sunday.rawValue
        let closesRings = mostWalked || sample(number, salt: 20, count: 100) < 27
        let bedtime = lateNight ? 155 : bestSleep ? -68 : sample(number, salt: 21, count: 151) - 75
        var wake = 390 + sample(number, salt: 22, count: 91)
        wake = min(max(wake, bedtime + 371), bedtime + 518)
        if bestSleep { wake = 450 }
        if lateNight { wake = 570 }
        let deepMinutes = bestSleep ? 140 : 42 + sample(number, salt: 23, count: 69)
        let awakeMinutes = bestSleep ? 8 : 7 + sample(number, salt: 24, count: 5)
        let remMinutes = 60 + sample(number, salt: 25, count: 53)
        let sleepStart = time(bedtime, on: day)
        let sleepEnd = time(wake, on: day)
        let sleepMinutes = Int(sleepEnd.timeIntervalSince(sleepStart) / 60) - awakeMinutes
        let coreMinutes = sleepMinutes - deepMinutes - remMinutes

        var summary = HealthSummary(date: day)
        summary.id = identifier(.health, number, year: year)
        summary.steps = mostWalked ? 26_420 : 5_500 + sample(number, salt: 26, count: 8001)
        let openRing = sample(number, salt: 27, count: 3)
        summary.activeEnergy = closesRings || openRing != 0
            ? Double(450 + sample(number, salt: 28, count: 246)) : Double(220 + sample(number, salt: 28, count: 230))
        summary.exerciseMinutes = closesRings || openRing != 1
            ? Double(30 + sample(number, salt: 29, count: 53)) : Double(10 + sample(number, salt: 29, count: 20))
        summary.standHours = closesRings || openRing != 2
            ? Double(12 + sample(number, salt: 30, count: 4)) : Double(7 + sample(number, salt: 30, count: 5))
        summary.activeEnergyGoal = 450
        summary.exerciseMinutesGoal = 30
        summary.standHoursGoal = 12
        summary.fitnessMoveMode = .energy
        summary.sleepStart = sleepStart
        summary.sleepEnd = sleepEnd
        summary.sleepHours = Double(sleepMinutes) / 60

        let stages: [(SleepStageType, Int)] = [
            (.core, coreMinutes / 3), (.deep, deepMinutes * 2 / 3), (.rem, remMinutes / 3),
            (.awake, awakeMinutes), (.core, coreMinutes / 3), (.deep, deepMinutes - deepMinutes * 2 / 3),
            (.core, coreMinutes - 2 * (coreMinutes / 3)), (.rem, remMinutes - remMinutes / 3)
        ]
        var stageStart = sleepStart
        for (index, stage) in stages.enumerated() {
            let end = stageStart.addingTimeInterval(Double(stage.1 * 60))
            summary.sleepStages.append(SleepStage(id: identifier(.sleepStage, number * 10 + index, year: year),
                                                  start: stageStart, end: end, stage: stage.0))
            stageStart = end
        }
        return summary
    }

    private func letters() -> [Letter] {
        let delivery = time(540, on: date(9, 12))
        let endOfToday = addingDays(1, to: today)
        return [
            Letter(id: identifier(.letter, 1), content: "来年の私へ。朝のストレッチは続いていますか。結果が出なかった日も、小さく続けたことを覚えていてね。今度は冬の海を見に行こう。",
                   createdAt: time(1260, on: date(1, 18)), deliveryDate: time(540, on: date(1, 18, year: year + 1)),
                   status: .sealed, dismissedFromHome: true),
            Letter(id: identifier(.letter, 2), content: "秋の私へ。展示会の準備で机がいっぱいになっている頃かな。忙しいときこそ、一駅分だけ歩いて、帰り道の空を見上げてみて。",
                   createdAt: time(1200, on: date(2, 15)), deliveryDate: delivery,
                   status: .opened, openedAt: time(1140, on: date(9, 12)), dismissedFromHome: true)
        ].filter { $0.createdAt < endOfToday && ($0.openedAt ?? .distantPast) < endOfToday }
    }

    private func anniversaries() -> [Anniversary] {
        [
            Anniversary(id: identifier(.anniversary, 1), title: "ハーフマラソン完走", targetDate: date(10, 18),
                        type: .countdown, repeatsYearly: false, dateOnlyTimeZoneIdentifier: calendar.timeZone.identifier),
            Anniversary(id: identifier(.anniversary, 2), title: "写真日記スタート", targetDate: date(5, 4, year: year - 3),
                        type: .since, repeatsYearly: true, dateOnlyTimeZoneIdentifier: calendar.timeZone.identifier)
        ]
    }

    private func addPreviousYear(to snapshot: inout Snapshot) {
        let previous = year - 1
        let outings: [(Int, Int, String, String)] = [
            (1, 11, "新年のコーヒー会", "プライベート"), (2, 8, "フィルムを買いに行く", "趣味"),
            (3, 22, "上野で企画展", "趣味"), (4, 12, "仕事の目標面談", "仕事"),
            (5, 3, "海沿いをサイクリング", "旅行"), (6, 14, "英会話の体験", "勉強"),
            (7, 19, "花火大会の場所取り", "プライベート"), (8, 9, "北鎌倉を散歩", "旅行"),
            (9, 20, "制作の進捗レビュー", "仕事"), (10, 11, "友人と本を交換", "趣味"),
            (11, 8, "ハイキングの下見", "旅行"), (12, 13, "年末のランチ会", "プライベート")
        ]
        for (index, outing) in outings.enumerated() {
            let day = date(outing.0, outing.1, year: previous)
            let start = time(660 + index * 20, on: day)
            snapshot.events.append(CalendarEvent(id: identifier(.event, 900 + index, year: previous),
                                                 title: outing.2, startDate: start, endDate: start.addingTimeInterval(5400),
                                                 calendarName: outing.3))
            if index < 10 {
                snapshot.tasks.append(completedTask(id: 900 + index, title: Self.taskMenus[index % 3][index % 8],
                                                    on: day, year: previous, highPriority: index == 2 || index == 7))
                snapshot.health.append(health(on: day, year: previous))
            }
        }
        snapshot.diaries.append(contentsOf: previousYearDiaries(year: previous))
    }
}
#endif
