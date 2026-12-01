//
//  DiaryEditorView.swift
//  lifelog
//
//  Created by Codex on 2025/11/14.
//

import SwiftUI
import PhotosUI
import MapKit
import UniformTypeIdentifiers
import _Concurrency

struct DiaryEditorView: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: DiaryViewModel
    @StateObject private var textDraft: LongFormTextDraft
    @ObservedObject private var monetization = MonetizationService.shared
    @ObservedObject private var tagManager = EmotionTagManager.shared
    @State private var selection: [PhotosPickerItem] = []
    @State private var showLocationPicker = false
    @State private var pendingLocationSelection: DiaryLocation?
    @State private var locationTagEditorContext: LocationTagEditorContext?
    @State private var selectedPhoto: PhotoSelection?
    @State private var showTagManager = false
    @State private var isTagSectionExpanded = false
    @State private var diaryReminderEnabled: Bool = false
    @State private var diaryReminderTime: Date = Date()
    @State private var isImportingPhotos = false
    @State private var photoLinkContext: PhotoLinkContext?
    @State private var showPaywall = false
    @State private var showDiaryVideoPremiumAlert = false
    @State private var linkedPhotoPathsCache: Set<String> = []
    @State private var selectedEmotionTagHashes: Set<String> = []
    
    init(store: AppDataStore, date: Date) {
        let viewModel = DiaryViewModel(store: store, date: date)
        _viewModel = StateObject(wrappedValue: viewModel)
        _textDraft = StateObject(wrappedValue: LongFormTextDraft(text: viewModel.textDraft))
        _selectedEmotionTagHashes = State(initialValue: Self.emotionTagHashes(in: viewModel.textDraft))
    }

    var body: some View {
        Form {
            entrySection
            moodSection
            emotionTagsSection
            conditionSection
            locationSection
            photosSection
        }
        .appThemeBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 12) {
                    Button {
                        navigateDay(offset: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                    }
                    
                    Text(viewModel.entry.displayDate.jaMonthDayWeekdayString)
                        .font(.headline)
                    
                    Button {
                        navigateDay(offset: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.body.weight(.semibold))
                    }
                    .disabled(Calendar.current.isDateInToday(viewModel.entry.displayDate))
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("完了") {
                    viewModel.flushPendingTextSave()
                    HapticManager.success()
                    dismiss()
                }
            }
        }
        .gesture(
            DragGesture(minimumDistance: 50, coordinateSpace: .local)
                .onEnded { value in
                    let horizontal = value.translation.width
                    let vertical = value.translation.height
                    // 水平方向が優勢な場合のみ
                    if abs(horizontal) > abs(vertical) {
                        if horizontal > 0 {
                            // 右スワイプ → 前日
                            navigateDay(offset: -1)
                        } else {
                            // 左スワイプ → 翌日
                            if !Calendar.current.isDateInToday(viewModel.entry.displayDate) {
                                navigateDay(offset: 1)
                            }
                        }
                    }
                }
        )
        .onAppear {
            syncSelectedEmotionTags(in: textDraft.text)
            // 日記リマインダー設定を読み込み
            diaryReminderEnabled = viewModel.store.diaryReminderEnabled
            let calendar = Calendar.current
            diaryReminderTime = calendar.date(bySettingHour: viewModel.store.diaryReminderHour,
                                               minute: viewModel.store.diaryReminderMinute,
                                               second: 0,
                                               of: Date()) ?? Date()
        }
        .onDisappear {
            viewModel.flushPendingTextSave()
        }
        .onChange(of: selection) { _, newSelection in
            guard newSelection.isEmpty == false else { return }
            selection = []
            let items = DiaryMediaPicker.importableItems(from: newSelection, canUseDiaryVideo: monetization.canUseDiaryVideo)
            showDiaryVideoPremiumAlert = items.count < newSelection.count
            guard !items.isEmpty else { return }
            isImportingPhotos = true
            _Concurrency.Task {
                let summary = await viewModel.importPhotos(from: items)
                await MainActor.run {
                    isImportingPhotos = false
                    showPhotoImportToast(summary)
                }
            }
        }
        .task(id: linkedPhotoInputs) {
            let paths = await viewModel.linkedDiaryPhotoPaths()
            guard !_Concurrency.Task.isCancelled else { return }
            linkedPhotoPathsCache = paths
        }
        .onChange(of: viewModel.entry.date) { _, _ in
            replaceEditorText(viewModel.textDraft, syncViewModel: false)
        }
        .onChange(of: scenePhase, initial: false) { _, newPhase in
            if newPhase != .active {
                viewModel.flushPendingTextSave()
            }
        }
        .fullScreenCover(item: $selectedPhoto) { selection in
            DiaryPhotoViewerView(viewModel: viewModel,
                                 initialIndex: selection.index,
                                 onIndexChanged: { newIndex in
                                     selectedPhoto?.index = newIndex
                                 })
        }
        .sheet(isPresented: $showTagManager) {
            EmotionTagManagerView()
        }
        .sheet(isPresented: $showPaywall) {
            PremiumPaywallView()
        }
        .diaryVideoPremiumAlert(isPresented: $showDiaryVideoPremiumAlert, showPaywall: $showPaywall)
        .sheet(isPresented: $showLocationPicker, onDismiss: {
            guard let pendingLocationSelection else { return }
            self.pendingLocationSelection = nil
            guard monetization.canUseDiaryLocation else {
                showPaywall = true
                return
            }
            if let locationID = viewModel.addLocation(pendingLocationSelection) {
                locationTagEditorContext = LocationTagEditorContext(locationID: locationID,
                                                                    isPromptForNewLocation: true)
            }
        }) {
            DiaryLocationPickerView(isPresented: $showLocationPicker,
                                    initialCoordinate: locationSeedCoordinate,
                                    pastEntries: viewModel.store.diaryEntries) { location in
                pendingLocationSelection = location
            }
            .presentationDetents([.large])
        }
        .sheet(item: $photoLinkContext) { context in
            PhotoLocationLinkSheet(context: context, viewModel: viewModel, onImportSummary: { summary in
                showPhotoImportToast(summary)
            })
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $locationTagEditorContext) { context in
            if let location = viewModel.entry.locations.first(where: { $0.id == context.locationID }) {
                LocationVisitTagPickerSheet(locationName: location.name,
                                           selectedTags: location.visitTags,
                                           store: viewModel.store,
                                           isPromptForNewLocation: context.isPromptForNewLocation,
                                           onSave: { tags in
                                               viewModel.updateVisitTags(for: context.locationID, tags: tags)
                                           },
                                           onGlobalRename: { oldName, newName in
                                               viewModel.applyVisitTagRename(oldName: oldName, newName: newName)
                                           },
                                           onGlobalDelete: { deletedName in
                                               viewModel.applyVisitTagDeletion(name: deletedName)
                                           })
                    .presentationDetents([.medium, .large])
            } else {
                Color.clear
            }
        }
    }

    private func navigateDay(offset: Int) {
        guard let newDate = Calendar.current.date(byAdding: .day, value: offset, to: viewModel.entry.displayDate) else { return }
        // 未来の日付には移動しない
        if newDate > Date() { return }
        HapticManager.light()
        viewModel.loadEntry(for: newDate)
        replaceEditorText(viewModel.textDraft, syncViewModel: false)
    }

    private func replaceEditorText(_ newText: String, syncViewModel: Bool) {
        textDraft.replaceText(newText)
        syncSelectedEmotionTags(in: newText)
        if syncViewModel {
            viewModel.update(text: newText)
        }
    }

    private func syncSelectedEmotionTags(in text: String) {
        let nextHashes = Self.emotionTagHashes(in: text)
        if selectedEmotionTagHashes != nextHashes {
            selectedEmotionTagHashes = nextHashes
        }
    }

    private static func emotionTagHashes(in text: String) -> Set<String> {
        let manager = EmotionTagManager.shared
        let allHashes = MoodLevel.allCases.flatMap { mood in
            manager.tags(for: mood.rawValue).map(\.hashTag)
        }
        return Set(allHashes.filter { DiaryEmotionHashtag.contains($0, in: text) })
    }

    private var moodBinding: Binding<MoodLevel> {
        Binding<MoodLevel>(
            get: { viewModel.entry.mood ?? .neutral },
            set: { viewModel.update(mood: $0) }
        )
    }

    private var conditionBinding: Binding<Int> {
        Binding<Int>(
            get: { viewModel.entry.conditionScore ?? 3 },
            set: { viewModel.update(condition: $0) }
        )
    }

    private var entrySection: some View {
        Section("本文") {
            ZStack(alignment: .topLeading) {
                Text("ここに文章を入力")
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 8)
                    .opacity(textDraft.isEmpty ? 1 : 0)
                    .allowsHitTesting(false)
                LongFormTextView(text: textDraft.text,
                                 textVersion: textDraft.version,
                                 onTextChange: { newValue in
                                     textDraft.updateFromEditor(newValue)
                                     viewModel.update(text: newValue)
                                     syncSelectedEmotionTags(in: newValue)
                                 },
                                 textContainerInset: UIEdgeInsets(top: 8, left: 6, bottom: 8, right: 6))
                    .frame(minHeight: 220, alignment: .topLeading)
            }
            Text("感じたことを自由に書き留めましょう。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
    
    private var moodSection: some View {
        Section("気分") {
            Picker("気分", selection: moodBinding) {
                ForEach(MoodLevel.allCases) { mood in
                    Text("\(mood.emoji) \(mood.rawValue)")
                        .tag(mood)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    private var emotionTagsSection: some View {
        let moodValue = (viewModel.entry.mood ?? .neutral).rawValue
        let availableTags = tagManager.tags(for: moodValue)
        
        return Section {
            DisclosureGroup(isExpanded: $isTagSectionExpanded) {
                VStack(alignment: .leading, spacing: 12) {
                    // タグボタン一覧
                    FlowLayout(spacing: 8) {
                        ForEach(availableTags) { tag in
                            let isSelected = selectedEmotionTagHashes.contains(tag.hashTag) || DiaryEmotionHashtag.contains(tag.hashTag, in: textDraft.text)
                            Button {
                                toggleTag(tag)
                            } label: {
                                Text(tag.displayText)
                                    .font(.caption)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground),
                                               in: Capsule())
                                    .foregroundStyle(isSelected ? (theme?.onAccent ?? .white) : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    // タグ管理ボタン
                    Button {
                        showTagManager = true
                    } label: {
                        HStack {
                            Image(systemName: "tag")
                            Text("タグを管理")
                        }
                        .font(.subheadline)
                        .foregroundStyle(Color.accentColor)
                    }
                }
            } label: {
                Text("感情タグ")
                    .font(.body)
                    .foregroundStyle(.primary)
            }
        } footer: {
            if isTagSectionExpanded {
                Text("タップでタグを本文の末尾に追加/削除します")
            }
        }
    }
    
    private func toggleTag(_ tag: EmotionTag) {
        HapticManager.soft()
        let text = DiaryEmotionHashtag.toggling(tag.hashTag, in: textDraft.text)
        replaceEditorText(text, syncViewModel: true)
    }

    private var conditionSection: some View {
        Section("体調") {
            Picker("体調", selection: conditionBinding) {
                ForEach(conditionLevels, id: \.value) { level in
                    Text(level.displayText)
                        .tag(level.value)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    @ViewBuilder
    private var locationSection: some View {
        Section("場所") {
            if monetization.canUseDiaryLocation {
                // docs/requirements.md §4.4 日記: 位置情報ログ
                if viewModel.entry.locations.isEmpty {
                    Text("訪れた場所を残しておきましょう。地図を動かしてお店やスポットを選べます。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    DiaryLocationsMapView(locations: viewModel.entry.locations)
                        .equatable()
                        .frame(height: 120)
                        .cornerRadius(12)
                    VStack(spacing: 8) {
                        ForEach(viewModel.entry.locations) { location in
                            DiaryLocationRow(location: location,
                                             store: viewModel.store,
                                             onLink: {
                                                 photoLinkContext = .location(location.id)
                                             },
                                             onEditTags: {
                                                 locationTagEditorContext = LocationTagEditorContext(locationID: location.id,
                                                                                                     isPromptForNewLocation: false)
                                             },
                                             onRemove: {
                                                 viewModel.removeLocation(id: location.id)
                                             })
                            .equatable()
                        }
                    }
                }
                Button {
                    showLocationPicker = true
                } label: {
                    Label("場所を追加", systemImage: "mappin.and.ellipse")
                }
            } else {
                PremiumLockCard(title: String(localized: "場所保存"),
                                message: monetization.diaryLocationMessage(),
                                actionTitle: String(localized: "プランを見る")) {
                    showPaywall = true
                }
            }
        }
    }

    private var locationSeedCoordinate: CLLocationCoordinate2D {
        if let location = viewModel.entry.locations.last {
            return location.coordinate
        }
        if let lat = viewModel.entry.latitude, let lon = viewModel.entry.longitude {
            return CLLocationCoordinate2D(latitude: lat, longitude: lon)
        }
        return viewModel.recentLocationCoordinate()
            ?? CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125)
    }

    private var photosSection: some View {
        Section("diaryMedia.title") {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack {
                    DiaryPhotoThumbnailList(photoPaths: viewModel.entry.photoPaths,
                                            favoritePhotoPath: viewModel.entry.favoritePhotoPath,
                                            linkedPhotoPaths: linkedPhotoPathsCache,
                                            showFavorite: true,
                                            showDelete: false,
                                            onSetFavorite: { index in
                                                viewModel.setFavoritePhoto(at: index)
                                                HapticManager.light()
                                            },
                                            onOpen: { index in
                                                selectedPhoto = PhotoSelection(index: index)
                                            },
                                            onLink: { path in
                                                guard monetization.canUseDiaryLocation else {
                                                    showPaywall = true
                                                    return
                                                }
                                                photoLinkContext = .photo(path)
                                            },
                                            onDelete: nil)
                    PhotosPicker(selection: $selection,
                                 maxSelectionCount: nil,
                                 selectionBehavior: .ordered,
                                 matching: .any(of: [.images, .videos]),
                                 preferredItemEncoding: .current,
                                 photoLibrary: .shared()) {
                        VStack {
                            if isImportingPhotos {
                                ProgressView()
                                    .progressViewStyle(.circular)
                            } else {
                                Image(systemName: "plus")
                                    .font(.title3)
                                Text("追加")
                            }
                        }
                        .frame(width: 80, height: 80)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .accessibilityLabel(Text("diaryMedia.add"))
                    .disabled(isImportingPhotos)
                }
            }
            Text(String(format: String(localized: "diaryMedia.count"), viewModel.entry.photoPaths.count))
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(isImportingPhotos ? String(localized: "diaryMedia.importing") : String(localized: "diaryMedia.help"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private struct LinkedPhotoInputs: Hashable {
        let entryID: UUID
        let photoPaths: [String]
        let locationPhotoPaths: [[String]]
    }

    private var linkedPhotoInputs: LinkedPhotoInputs {
        LinkedPhotoInputs(entryID: viewModel.entry.id,
                          photoPaths: viewModel.entry.photoPaths,
                          locationPhotoPaths: viewModel.entry.locations.map(\.photoPaths))
    }

    private func showPhotoImportToast(_ summary: DiaryViewModel.PhotoImportSummary) {
        guard summary.hasIssues || summary.addedCount == 0 else { return }
        var lines: [String] = []
        if summary.addedCount > 0 {
            lines.append(String(format: String(localized: "diaryMedia.import.added"), summary.addedCount))
        }
        if summary.skippedCount > 0 {
            lines.append(String(format: String(localized: "diaryMedia.import.skipped"), summary.skippedCount))
        }
        if summary.failedLoadCount > 0 {
            lines.append(String(format: String(localized: "diaryMedia.import.loadFailed"), summary.failedLoadCount))
        }
        if summary.failedSaveCount > 0 {
            lines.append(String(format: String(localized: "diaryMedia.import.saveFailed"), summary.failedSaveCount))
        }
        guard lines.isEmpty == false else { return }
        let emoji = summary.addedCount > 0 ? "🖼️" : "⚠️"
        ToastManager.shared.show(emoji: emoji, message: lines.joined(separator: "\n"))
    }

    private var conditionLevels: [ConditionLevel] {
        [
            ConditionLevel(value: 1, emoji: "😫"),
            ConditionLevel(value: 2, emoji: "😟"),
            ConditionLevel(value: 3, emoji: "😐"),
            ConditionLevel(value: 4, emoji: "🙂"),
            ConditionLevel(value: 5, emoji: "😄")
        ]
    }

    private var diaryReminderSection: some View {
        Section("日記リマインダー") {
            Toggle("毎日通知", isOn: $diaryReminderEnabled)
                .onChange(of: diaryReminderEnabled) { _, newValue in
                    let calendar = Calendar.current
                    let hour = calendar.component(.hour, from: diaryReminderTime)
                    let minute = calendar.component(.minute, from: diaryReminderTime)
                    viewModel.store.updateDiaryReminder(enabled: newValue, hour: hour, minute: minute)
                }
            if diaryReminderEnabled {
                DatePicker("通知時刻", selection: $diaryReminderTime, displayedComponents: .hourAndMinute)
                    .onChange(of: diaryReminderTime) { _, newValue in
                        let calendar = Calendar.current
                        let hour = calendar.component(.hour, from: newValue)
                        let minute = calendar.component(.minute, from: newValue)
                        viewModel.store.updateDiaryReminder(enabled: diaryReminderEnabled, hour: hour, minute: minute)
                    }
            }
            Text("オンにすると毎日指定時刻に日記のリマインダーが届きます。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct DiaryLocationsMapView: View, Equatable {
    let locations: [DiaryLocation]

    static func ==(lhs: DiaryLocationsMapView, rhs: DiaryLocationsMapView) -> Bool {
        let lhsKeys = lhs.locations.map { "\($0.id.uuidString)|\($0.name)|\($0.address ?? "")|\($0.latitude)|\($0.longitude)" }
        let rhsKeys = rhs.locations.map { "\($0.id.uuidString)|\($0.name)|\($0.address ?? "")|\($0.latitude)|\($0.longitude)" }
        return lhsKeys == rhsKeys
    }

    var body: some View {
        Map(initialPosition: .region(region(for: locations)), interactionModes: []) {
            ForEach(locations) { location in
                Marker(location.name, coordinate: location.coordinate)
            }
        }
        .mapStyle(.standard(elevation: .flat))
    }

    private func region(for locations: [DiaryLocation]) -> MKCoordinateRegion {
        guard let first = locations.first else {
            return MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 35.681236, longitude: 139.767125),
                                      span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02))
        }
        if locations.count == 1 {
            return MKCoordinateRegion(center: first.coordinate,
                                      span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01))
        }
        let latitudes = locations.map { $0.latitude }
        let longitudes = locations.map { $0.longitude }
        let minLat = latitudes.min() ?? first.latitude
        let maxLat = latitudes.max() ?? first.latitude
        let minLon = longitudes.min() ?? first.longitude
        let maxLon = longitudes.max() ?? first.longitude
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat) / 2,
                                            longitude: (minLon + maxLon) / 2)
        let span = MKCoordinateSpan(latitudeDelta: max(0.01, (maxLat - minLat) * 1.8),
                                    longitudeDelta: max(0.01, (maxLon - minLon) * 1.8))
        return MKCoordinateRegion(center: center, span: span)
    }
}

private struct DiaryLocationRow: View, Equatable {
    let location: DiaryLocation
    @ObservedObject var store: AppDataStore
    let onLink: () -> Void
    let onEditTags: () -> Void
    let onRemove: () -> Void

    static func ==(lhs: DiaryLocationRow, rhs: DiaryLocationRow) -> Bool {
        lhs.location == rhs.location
    }

    var body: some View {
        let photoCount = location.photoPaths.count
        let tagCount = location.visitTags.count
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(location.name)
                        .font(.body)
                    if let address = location.address, address.isEmpty == false {
                        Text(address)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button {
                    onLink()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "photo.on.rectangle.angled")
                        Text(String(format: String(localized: "diaryMedia.place.count"), photoCount))
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(photoCount == 0 ? .secondary : .primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.secondarySystemBackground), in: Capsule())
                }
                .buttonStyle(.plain)
                Button {
                    onEditTags()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "tag")
                        Text(tagCount == 0 ? "タグ" : "タグ \(tagCount)")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tagCount == 0 ? .secondary : .primary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.secondarySystemBackground), in: Capsule())
                }
                .buttonStyle(.plain)
                Button {
                    onRemove()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            if location.visitTags.isEmpty == false {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(location.visitTags, id: \.self) { tag in
                            HStack(spacing: 4) {
                                LocationVisitTagSwatch(colorHex: store.locationVisitTagColorHex(named: tag), size: 8)
                                Text(BuiltInDisplayName.locationVisitTag(tag))
                            }
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color(.tertiarySystemBackground), in: Capsule())
                        }
                    }
                }
            }
            if location.photoPaths.isEmpty == false {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(location.photoPaths, id: \.self) { path in
                            AsyncThumbnailImage(path: path, size: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
        }
        .padding(10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct LocationTagEditorContext: Identifiable {
    let locationID: UUID
    let isPromptForNewLocation: Bool
    var id: String { locationID.uuidString }
}

private struct LocationVisitTagPickerSheet: View {
    let locationName: String
    @ObservedObject var store: AppDataStore
    let isPromptForNewLocation: Bool
    let onSave: ([String]) -> Void
    let onGlobalRename: (String, String) -> Void
    let onGlobalDelete: (String) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var workingTags: [String]
    @State private var draftTagName: String = ""
    @State private var messageText: String?
    @State private var showTagManager = false
    
    init(locationName: String,
         selectedTags: [String],
         store: AppDataStore,
         isPromptForNewLocation: Bool,
         onSave: @escaping ([String]) -> Void,
         onGlobalRename: @escaping (String, String) -> Void,
         onGlobalDelete: @escaping (String) -> Void) {
        self.locationName = locationName
        _store = ObservedObject(wrappedValue: store)
        self.isPromptForNewLocation = isPromptForNewLocation
        self.onSave = onSave
        self.onGlobalRename = onGlobalRename
        self.onGlobalDelete = onGlobalDelete
        _workingTags = State(initialValue: DiaryVisitTagNormalizer.normalize(selectedTags, limit: AppDataStore.maxLocationVisitTagsPerVisit))
    }
    
    private var maxTags: Int { AppDataStore.maxLocationVisitTagsPerVisit }
    private var maxTagLength: Int { AppDataStore.maxLocationVisitTagNameLength }
    private var orderedDefinitions: [LocationVisitTagDefinition] {
        store.locationVisitTagDefinitions.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    var body: some View {
        NavigationStack {
            listContent
            .appThemeBackground()
            .navigationTitle("訪問タグ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") {
                        onSave(DiaryVisitTagNormalizer.normalize(workingTags, limit: maxTags))
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showTagManager) {
                LocationVisitTagManagerView(store: store,
                                            onTagRenamed: { oldName, newName in
                                                applyRename(oldName: oldName, newName: newName)
                                                onGlobalRename(oldName, newName)
                                            },
                                            onTagDeleted: { deletedName in
                                                applyDeletion(name: deletedName)
                                                onGlobalDelete(deletedName)
                                            })
            }
            .alert("タグ", isPresented: isMessageAlertPresented) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(messageText ?? "")
            }
        }
    }

    private var isMessageAlertPresented: Binding<Bool> {
        Binding(
            get: { messageText != nil },
            set: { newValue in
                if newValue == false {
                    messageText = nil
                }
            }
        )
    }

    private var listContent: some View {
        List {
            promptSection
            selectedTagsSection
            selectableTagsSection
            addTagSection
            manageSection
        }
    }

    @ViewBuilder
    private var promptSection: some View {
        if isPromptForNewLocation {
            Section {
                Text("「\(locationName)」にタグを付けます。あとから変更もできます。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var selectedTagsSection: some View {
        Section("選択中 (\(workingTags.count)/\(maxTags))") {
            if workingTags.isEmpty {
                Text("未タグ")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(workingTags, id: \.self) { tag in
                            HStack(spacing: 5) {
                                LocationVisitTagSwatch(colorHex: store.locationVisitTagColorHex(named: tag), size: 10)
                                Text(BuiltInDisplayName.locationVisitTag(tag))
                            }
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(Color(.secondarySystemBackground), in: Capsule())
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }

    private var selectableTagsSection: some View {
        Section("タグを選択") {
            ForEach(orderedDefinitions) { definition in
                Button {
                    toggleTag(definition.name)
                } label: {
                    HStack {
                        LocationVisitTagSwatch(colorHex: definition.colorHex, size: 12)
                        Text(BuiltInDisplayName.locationVisitTag(definition.name))
                        Spacer()
                        if containsTag(named: definition.name) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(Color.accentColor)
                        }
                    }
                }
            }
        }
    }

    private var addTagSection: some View {
        Section("タグを追加") {
            HStack(spacing: 8) {
                TextField("新しいタグ名", text: $draftTagName)
                Button("追加") {
                    createTag()
                }
                .buttonStyle(.borderedProminent)
                .disabled(draftTagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            Text("タグ名は\(maxTagLength)文字以内。絵文字も使えます。")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private var manageSection: some View {
        Section {
            Button("タグ管理") {
                showTagManager = true
            }
        }
    }
    
    private func toggleTag(_ name: String) {
        if let index = indexOfTag(named: name) {
            workingTags.remove(at: index)
            return
        }
        guard workingTags.count < maxTags else {
            messageText = String(localized: "1つの場所訪問には最大\(maxTags)件まで設定できます。")
            return
        }
        workingTags.append(name)
        workingTags = DiaryVisitTagNormalizer.normalize(workingTags, limit: maxTags)
    }
    
    private func createTag() {
        do {
            let created = try store.createLocationVisitTag(named: draftTagName)
            draftTagName = ""
            if containsTag(named: created.name) == false {
                toggleTag(created.name)
            }
        } catch {
            messageText = (error as? AppDataStore.LocationVisitTagError)?.errorDescription
                ?? String(localized: "タグの追加に失敗しました。")
        }
    }
    
    private func containsTag(named name: String) -> Bool {
        indexOfTag(named: name) != nil
    }
    
    private func indexOfTag(named name: String) -> Int? {
        let key = DiaryVisitTagNormalizer.key(for: name)
        return workingTags.firstIndex { DiaryVisitTagNormalizer.key(for: $0) == key }
    }
    
    private func applyRename(oldName: String, newName: String) {
        let oldKey = DiaryVisitTagNormalizer.key(for: oldName)
        for index in workingTags.indices where DiaryVisitTagNormalizer.key(for: workingTags[index]) == oldKey {
            workingTags[index] = newName
        }
        workingTags = DiaryVisitTagNormalizer.normalize(workingTags, limit: maxTags)
    }
    
    private func applyDeletion(name: String) {
        let deletedKey = DiaryVisitTagNormalizer.key(for: name)
        workingTags.removeAll { DiaryVisitTagNormalizer.key(for: $0) == deletedKey }
        workingTags = DiaryVisitTagNormalizer.normalize(workingTags, limit: maxTags)
    }
}

private struct LocationVisitTagManagerView: View {
    @ObservedObject var store: AppDataStore
    let onTagRenamed: (String, String) -> Void
    let onTagDeleted: (String) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var draftTagName: String = ""
    @State private var messageText: String?
    @State private var renameTarget: LocationVisitTagDefinition?
    @State private var renameDraft: String = ""
    @State private var deleteTarget: LocationVisitTagDefinition?
    @State private var deleteAffectedCount: Int = 0
    
    private var orderedDefinitions: [LocationVisitTagDefinition] {
        store.locationVisitTagDefinitions.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(orderedDefinitions) { definition in
                        HStack(spacing: 8) {
                            Image(systemName: "line.3.horizontal")
                                .foregroundStyle(.tertiary)
                            ColorPicker(selection: colorSelection(for: definition), supportsOpacity: false) {
                                Text("タグ「\(BuiltInDisplayName.locationVisitTag(definition.name))」の色")
                            }
                            .labelsHidden()
                            .fixedSize()
                            Text(BuiltInDisplayName.locationVisitTag(definition.name))
                            Spacer()
                            Button {
                                renameDraft = definition.name
                                renameTarget = definition
                            } label: {
                                Image(systemName: "pencil")
                            }
                            .buttonStyle(.plain)
                            .foregroundStyle(.secondary)
                            Button(role: .destructive) {
                                deleteTarget = definition
                                deleteAffectedCount = affectedVisitCount(for: definition.name)
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .onMove { source, destination in
                        store.moveLocationVisitTag(from: source, to: destination)
                    }
                } header: {
                    Text("タグ一覧")
                } footer: {
                    Text("タグの色は振り返りの地図に表示されます。")
                }
                
                Section("タグを追加") {
                    HStack(spacing: 8) {
                        TextField("新しいタグ名", text: $draftTagName)
                        Button("追加") {
                            do {
                                _ = try store.createLocationVisitTag(named: draftTagName)
                                draftTagName = ""
                            } catch {
                                messageText = (error as? AppDataStore.LocationVisitTagError)?.errorDescription
                                    ?? String(localized: "タグの追加に失敗しました。")
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(draftTagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
                
                Section {
                    Button("初期タグを追加") {
                        let added = store.reAddDefaultLocationVisitTags()
                        if added == 0 {
                            messageText = String(localized: "追加できる初期タグはありません。")
                        } else {
                            messageText = String(localized: "初期タグを\(added)件追加しました。")
                        }
                    }
                }
            }
            .appThemeBackground()
            .navigationTitle("訪問タグ管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                }
            }
            .alert("タグ名を変更", isPresented: Binding(get: {
                renameTarget != nil
            }, set: { newValue in
                if newValue == false {
                    renameTarget = nil
                }
            }), actions: {
                TextField("タグ名", text: $renameDraft)
                Button("キャンセル", role: .cancel) {
                    renameTarget = nil
                }
                Button("保存") {
                    guard let target = renameTarget else { return }
                    let oldName = target.name
                    do {
                        try store.renameLocationVisitTag(id: target.id, to: renameDraft)
                        onTagRenamed(oldName, renameDraft.trimmingCharacters(in: .whitespacesAndNewlines))
                        renameTarget = nil
                    } catch {
                        messageText = (error as? AppDataStore.LocationVisitTagError)?.errorDescription
                            ?? String(localized: "タグ名の変更に失敗しました。")
                    }
                }
            }, message: {
                Text("タグ名は\(AppDataStore.maxLocationVisitTagNameLength)文字以内です。")
            })
            .alert("タグを削除", isPresented: Binding(get: {
                deleteTarget != nil
            }, set: { newValue in
                if newValue == false {
                    deleteTarget = nil
                }
            }), actions: {
                Button("キャンセル", role: .cancel) {
                    deleteTarget = nil
                }
                Button("削除", role: .destructive) {
                    guard let target = deleteTarget else { return }
                    _ = store.deleteLocationVisitTag(id: target.id)
                    onTagDeleted(target.name)
                    deleteTarget = nil
                }
            }, message: {
                let name = deleteTarget?.name ?? ""
                Text("「\(name)」を全訪問(\(deleteAffectedCount)件)から削除します。")
            })
            .alert("タグ", isPresented: Binding(get: {
                messageText != nil
            }, set: { newValue in
                if newValue == false {
                    messageText = nil
                }
            }), actions: {
                Button("OK", role: .cancel) { }
            }, message: {
                Text(messageText ?? "")
            })
        }
    }

    private func colorSelection(for definition: LocationVisitTagDefinition) -> Binding<Color> {
        Binding(
            get: {
                let colorHex = store.locationVisitTagDefinitions.first(where: { $0.id == definition.id })?.colorHex
                    ?? definition.colorHex
                return Color(hex: colorHex) ?? .gray
            },
            set: { selected in
                guard let colorHex = selected.cgColor?.hexString else { return }
                do {
                    try store.updateLocationVisitTagColor(id: definition.id, colorHex: colorHex)
                } catch {
                    messageText = (error as? AppDataStore.LocationVisitTagError)?.errorDescription
                        ?? String(localized: "タグの色の変更に失敗しました。")
                }
            }
        )
    }
    
    private func affectedVisitCount(for tagName: String) -> Int {
        let key = DiaryVisitTagNormalizer.key(for: tagName)
        var count = 0
        for entry in store.diaryEntries {
            for location in entry.locations {
                if location.visitTags.contains(where: { DiaryVisitTagNormalizer.key(for: $0) == key }) {
                    count += 1
                }
            }
        }
        return count
    }
}

private struct PhotoSelection: Identifiable {
    let id = UUID()
    var index: Int
}

private enum PhotoLinkContext: Identifiable {
    case location(UUID)
    case photo(String)

    var id: String {
        switch self {
        case .location(let id):
            return "location-\(id.uuidString)"
        case .photo(let path):
            return "photo-\(path)"
        }
    }
}

private enum DiaryMediaPicker {
    static func importableItems(from items: [PhotosPickerItem], canUseDiaryVideo: Bool) -> [PhotosPickerItem] {
        guard !canUseDiaryVideo else { return items }
        // Match the diary importer's movie detection so mixed selections still import their photos.
        return items.filter { item in
            !item.supportedContentTypes.contains { $0.conforms(to: .movie) }
        }
    }
}

private extension View {
    func diaryVideoPremiumAlert(isPresented: Binding<Bool>, showPaywall: Binding<Bool>) -> some View {
        alert("プレミアム機能", isPresented: isPresented) {
            Button("プレミアムプランを見る") { showPaywall.wrappedValue = true }
            Button("あとで", role: .cancel) { }
        } message: {
            Text("日記に新しく動画を添付するには、プレミアムプランが必要です。")
        }
    }
}

private struct PhotoLocationLinkSheet: View {
    let context: PhotoLinkContext
    @ObservedObject var viewModel: DiaryViewModel
    let onImportSummary: (DiaryViewModel.PhotoImportSummary) -> Void
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var monetization = MonetizationService.shared

    @State private var selectedPhotoPaths: Set<String> = []
    @State private var selectedLocationIDs: Set<UUID> = []
    @State private var locationSelection: [PhotosPickerItem] = []
    @State private var isImportingLocationPhotos = false
    @State private var isPreparingSelection = true
    @State private var touchedLocationIDs: Set<UUID> = []
    @State private var showPaywall = false
    @State private var showDiaryVideoPremiumAlert = false

    private var isLocationMode: Bool {
        if case .location = context { return true }
        return false
    }

    private var currentLocation: DiaryLocation? {
        guard case .location(let id) = context else { return nil }
        return viewModel.entry.locations.first { $0.id == id }
    }

    private var currentPhotoPath: String? {
        guard case .photo(let path) = context else { return nil }
        return path
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLocationMode {
                    locationModeView
                } else {
                    photoModeView
                }
            }
            .appThemeBackground()
            .navigationTitle(isLocationMode ? String(localized: "diaryMedia.link.title") : String(localized: "場所を紐付け"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") {
                        applySelection()
                    }
                    .disabled(isPreparingSelection || isImportingLocationPhotos)
                }
            }
            .task(id: context.id) {
                isPreparingSelection = true
                await setupSelection()
                guard !_Concurrency.Task.isCancelled else { return }
                isPreparingSelection = false
            }
            .onChange(of: locationSelection) { _, newSelection in
                guard newSelection.isEmpty == false else { return }
                locationSelection = []
                let items = DiaryMediaPicker.importableItems(from: newSelection, canUseDiaryVideo: monetization.canUseDiaryVideo)
                showDiaryVideoPremiumAlert = items.count < newSelection.count
                guard !items.isEmpty else { return }
                isImportingLocationPhotos = true
                _Concurrency.Task {
                    let summary = await viewModel.importLocationPhotos(from: items, forLocation: currentLocation?.id)
                    await MainActor.run {
                        isImportingLocationPhotos = false
                        if summary.addedCount > 0 {
                            selectedPhotoPaths.formUnion(summary.addedPaths)
                        }
                        onImportSummary(summary)
                    }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PremiumPaywallView()
            }
            .diaryVideoPremiumAlert(isPresented: $showDiaryVideoPremiumAlert, showPaywall: $showPaywall)
        }
    }

    private var locationModeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let location = currentLocation {
                Text(location.name)
                    .font(.headline)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
            }
            let diaryPaths = viewModel.entry.photoPaths
            Text("diaryMedia.place.help")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
            if isImportingLocationPhotos {
                Text("diaryMedia.importing")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 16)
            }
            ScrollView {
                LazyVGrid(columns: photoGridColumns, spacing: 12) {
                    ForEach(diaryPaths, id: \.self) { path in
                        PhotoLinkTile(path: path,
                                      isSelected: selectedPhotoPaths.contains(path)
                                        || (isImportingLocationPhotos && currentLocation?.photoPaths.contains(path) == true)) {
                            togglePhoto(path)
                        }
                        .disabled(isImportingLocationPhotos || isPreparingSelection)
                    }
                    locationPhotoAddPicker
                }
                .padding(16)
            }
        }
    }

    private var locationPhotoAddPicker: some View {
        PhotosPicker(selection: $locationSelection,
                     maxSelectionCount: nil,
                     selectionBehavior: .ordered,
                     matching: .any(of: [.images, .videos]),
                     preferredItemEncoding: .current,
                     photoLibrary: .shared()) {
            VStack {
                if isImportingLocationPhotos {
                    ProgressView()
                        .progressViewStyle(.circular)
                } else {
                    Image(systemName: "plus")
                        .font(.title3)
                    Text("追加")
                }
            }
            .frame(width: 72, height: 72)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityLabel(Text("diaryMedia.add"))
        .disabled(isImportingLocationPhotos || isPreparingSelection)
    }

    private var photoModeView: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let path = currentPhotoPath {
                HStack(spacing: 12) {
                    AsyncThumbnailImage(path: path, size: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Text("diaryMedia.link.help")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            if viewModel.entry.locations.isEmpty {
                Text("場所がありません")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(viewModel.entry.locations) { location in
                        Button {
                            toggleLocation(location.id)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(location.name)
                                        .foregroundStyle(.primary)
                                    if let address = location.address, address.isEmpty == false {
                                        Text(address)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                if selectedLocationIDs.contains(location.id) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.accentColor)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }

    private var photoGridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(minimum: 72), spacing: 12), count: 4)
    }

    private func setupSelection() async {
        switch context {
        case .location(let id):
            if let location = viewModel.entry.locations.first(where: { $0.id == id }) {
                let availablePaths = Set(viewModel.entry.photoPaths + viewModel.entry.locationPhotoPaths)
                selectedPhotoPaths = Set(location.photoPaths.filter { availablePaths.contains($0) })
            }
        case .photo(let path):
            // Direct links display immediately while legacy equivalence is read
            // off-main. Do not overwrite a selection edited during that lookup.
            let directIDs = Set(viewModel.entry.locations.filter { $0.photoPaths.contains(path) }.map(\.id))
            selectedLocationIDs = PhotoLocationSelection.merge(resolvedIDs: directIDs,
                                                               selectedIDs: selectedLocationIDs,
                                                               touchedIDs: touchedLocationIDs)
            let linkedIDs = await viewModel.linkedLocationIDs(forPhoto: path)
            guard !_Concurrency.Task.isCancelled else { return }
            selectedLocationIDs = PhotoLocationSelection.merge(resolvedIDs: linkedIDs,
                                                               selectedIDs: selectedLocationIDs,
                                                               touchedIDs: touchedLocationIDs)
        }
    }

    private func togglePhoto(_ path: String) {
        if selectedPhotoPaths.contains(path) {
            selectedPhotoPaths.remove(path)
        } else {
            selectedPhotoPaths.insert(path)
        }
        if isLocationMode, let location = currentLocation {
            viewModel.updatePhotoLinks(forLocation: location.id, selectedPaths: Array(selectedPhotoPaths))
            if viewModel.entry.locationPhotoPaths.contains(path) {
                pruneUnlinkedLocationPhoto(path)
            }
        }
    }

    private func pruneUnlinkedLocationPhoto(_ path: String) {
        let stillLinked = viewModel.entry.locations.contains { $0.photoPaths.contains(path) }
        if stillLinked == false {
            viewModel.deleteLocationPhoto(path: path)
        }
    }

    private func toggleLocation(_ id: UUID) {
        touchedLocationIDs.insert(id)
        if selectedLocationIDs.contains(id) {
            selectedLocationIDs.remove(id)
        } else {
            selectedLocationIDs.insert(id)
        }
    }

    private func applySelection() {
        switch context {
        case .location(let id):
            viewModel.updatePhotoLinks(forLocation: id, selectedPaths: Array(selectedPhotoPaths))
        case .photo(let path):
            let ordered = viewModel.entry.locations
                .map(\.id)
                .filter { selectedLocationIDs.contains($0) }
            isPreparingSelection = true
            _Concurrency.Task {
                await viewModel.updateLocationLinks(forPhoto: path, selectedLocationIDs: ordered)
                dismiss()
            }
            return
        }
        dismiss()
    }
}

private struct PhotoLinkTile: View {
    let path: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button {
            onTap()
        } label: {
            ZStack(alignment: .topTrailing) {
                AsyncThumbnailImage(path: path, size: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? Color.accentColor : .white.opacity(0.9))
                    .padding(6)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct DiaryPhotoThumbnailList: View, Equatable {
    let photoPaths: [String]
    let favoritePhotoPath: String?
    let linkedPhotoPaths: Set<String>
    let showFavorite: Bool
    let showDelete: Bool
    let onSetFavorite: (Int) -> Void
    let onOpen: (Int) -> Void
    let onLink: (String) -> Void
    let onDelete: ((String) -> Void)?

    static func ==(lhs: DiaryPhotoThumbnailList, rhs: DiaryPhotoThumbnailList) -> Bool {
        lhs.photoPaths == rhs.photoPaths
        && lhs.favoritePhotoPath == rhs.favoritePhotoPath
        && lhs.linkedPhotoPaths == rhs.linkedPhotoPaths
        && lhs.showFavorite == rhs.showFavorite
        && lhs.showDelete == rhs.showDelete
    }

    var body: some View {
        ForEach(Array(photoPaths.enumerated()), id: \.element) { index, path in
            let isFavorite = favoritePhotoPath == path
            let isLinked = linkedPhotoPaths.contains(path)
            DiaryPhotoThumbnailItem(
                path: path,
                index: index,
                isFavorite: isFavorite,
                isLinked: isLinked,
                showFavorite: showFavorite,
                showDelete: showDelete,
                onSetFavorite: onSetFavorite,
                onOpen: onOpen,
                onLink: onLink,
                onDelete: onDelete
            )
        }
    }
}

// 個別のサムネイルアイテム（非同期読み込み）
private struct DiaryPhotoThumbnailItem: View {
    @Environment(\.appTheme) private var theme
    let path: String
    let index: Int
    let isFavorite: Bool
    let isLinked: Bool
    let showFavorite: Bool
    let showDelete: Bool
    let onSetFavorite: (Int) -> Void
    let onOpen: (Int) -> Void
    let onLink: (String) -> Void
    let onDelete: ((String) -> Void)?
    
    @State private var thumbnail: UIImage?
    
    var body: some View {
        Group {
            if let thumbnail = thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                ProgressView()
            }
        }
        .frame(width: 80, height: 80)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(alignment: .bottomLeading) {
            if PhotoStorage.isVideo(at: path) {
                DiaryVideoBadge()
                    .padding(4)
            }
        }
        .overlay(alignment: .topLeading) {
            if showFavorite {
                Button {
                    onSetFavorite(index)
                } label: {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.caption)
                        .foregroundStyle(isFavorite ? Color.yellow : Color.white)
                        .padding(6)
                        .background(.black.opacity(0.5), in: Circle())
                        .symbolEffect(.bounce, value: isFavorite)
                }
                .offset(x: -8, y: -8)
                .buttonStyle(.plain)
            } else if showDelete, let onDelete {
                Button {
                    onDelete(path)
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .padding(6)
                        .background(.black.opacity(0.5), in: Circle())
                }
                .offset(x: -8, y: -8)
                .buttonStyle(.plain)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                onLink(path)
            } label: {
                Image(systemName: "mappin.and.ellipse")
                    .font(.caption)
                    .foregroundStyle(isLinked ? (theme?.onAccent ?? .white) : Color.white.opacity(0.9))
                    .padding(6)
                    .background(isLinked ? Color.accentColor.opacity(0.9) : Color.black.opacity(0.45),
                                in: Circle())
            }
            .offset(x: 6, y: 6)
            .buttonStyle(.plain)
            .accessibilityLabel(Text("場所を紐付け"))
        }
        .onTapGesture {
            onOpen(index)
        }
        .task(id: path) {
            thumbnail = nil
            let image = await PhotoStorage.loadThumbnail(at: path)
            guard !_Concurrency.Task.isCancelled else { return }
            thumbnail = image
        }
    }
}

private struct ConditionLevel {
    let value: Int
    let emoji: String

    var displayText: String {
        "\(emoji) \(value)"
    }
}
