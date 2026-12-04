import Combine
import Foundation

@MainActor
final class YearInReviewViewModel: ObservableObject {
    @Published private(set) var availableYears: [Int] = []
    @Published var selectedYear: Int {
        didSet {
            guard selectedYear != oldValue else { return }
            cancelLoad()
            report = nil
            shareOptions = YearInReviewShareOptions()
        }
    }
    @Published private(set) var report: YearInReviewReport?
    @Published private(set) var isLoading = false
    @Published var shareOptions = YearInReviewShareOptions()

    private let store: AppDataStore
    private let loader: YearInReviewDataLoader
    private var loadTask: _Concurrency.Task<Void, Never>?
    private var loadID: UUID?

    init(store: AppDataStore, selectedYear: Int? = nil, loader: YearInReviewDataLoader? = nil) {
        self.store = store
        self.loader = loader ?? YearInReviewDataLoader()
        self.selectedYear = selectedYear ?? YearInReviewPeriod.civilCalendar().component(.year, from: Date())
    }

    nonisolated deinit {}

    func load(isDiaryTextHidden: Bool, weekStart: CalendarWeekStart, referenceDate: Date = Date()) async {
        let task = startLoad(isDiaryTextHidden: isDiaryTextHidden, weekStart: weekStart, referenceDate: referenceDate)
        await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }
    }

    func selectYear(
        _ year: Int, isDiaryTextHidden: Bool, weekStart: CalendarWeekStart, referenceDate: Date = Date()
    ) {
        selectedYear = year
        startLoad(isDiaryTextHidden: isDiaryTextHidden, weekStart: weekStart, referenceDate: referenceDate)
    }

    nonisolated func defaultLetterDelivery(
        for year: Int, referenceDate: Date = Date(), calendar: Calendar = .current
    ) -> (targetYear: Int, deliveryDate: Date) {
        YearInReviewPeriod.defaultLetterDelivery(for: year, referenceDate: referenceDate, calendar: calendar)
    }

    nonisolated func defaultLetterDeliveryDate(
        for year: Int, referenceDate: Date = Date(), calendar: Calendar = .current
    ) -> Date {
        defaultLetterDelivery(for: year, referenceDate: referenceDate, calendar: calendar).deliveryDate
    }

    private func cancelLoad() {
        loadTask?.cancel()
        loadTask = nil
        loadID = nil
        isLoading = false
    }

    @discardableResult
    private func startLoad(
        isDiaryTextHidden: Bool, weekStart: CalendarWeekStart, referenceDate: Date
    ) -> _Concurrency.Task<Void, Never> {
        loadTask?.cancel()
        let year = selectedYear
        let id = UUID()
        let calendar = YearInReviewPeriod.civilCalendar()
        let locale = Locale.current
        loadID = id
        isLoading = true
        // Clear any previous snippet before a reload with updated privacy settings.
        report = nil

        let task = _Concurrency.Task { [weak self, loader, store] in
            let loaded = await loader.loadReport(
                for: year, store: store, isDiaryTextHidden: isDiaryTextHidden, weekStart: weekStart,
                referenceDate: referenceDate, calendar: calendar, locale: locale
            )
            guard let self, self.loadID == id, self.selectedYear == year else { return }
            defer {
                if self.loadID == id {
                    self.isLoading = false
                    self.loadID = nil
                    self.loadTask = nil
                }
            }
            guard !_Concurrency.Task.isCancelled else { return }
            self.report = loaded
            var years = Set(await loader.loadAvailableYears(store: store, referenceDate: referenceDate, calendar: calendar))
            guard !_Concurrency.Task.isCancelled, self.loadID == id else { return }
            if loaded.hasAnyData { years.insert(year) }
            self.availableYears = years.sorted(by: >)
        }
        loadTask = task
        return task
    }
}
