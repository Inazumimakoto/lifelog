# App Store Localization & ASO Metadata

Updated December 4, 2026.

The 14 headings are App Store Connect metadata locales. The app supports 13 languages. Both Spanish listings use the app’s existing `es` localization. The `en-US`, `de-DE`, and `fr-FR` listings correspond to `en`, `de`, and `fr` in the app.

The US storefront supports Spanish (Mexico). Its Spanish product page includes Mexican search terms and relevant English terms absent from the US English name, subtitle, and keywords. This gives the US storefront a second keyword field of up to 100 characters. Check search coverage after publication. [Storefront languages](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations/) · [Localized keyword search](https://developer.apple.com/help/app-store-connect/manage-app-information/localize-app-information/)

Keyword labels count Unicode code points, including commas, up to 100. The team’s live Japanese search test found matches through the final term, バレットジャーナル, in a 99-character, 257-byte field. Apple’s product page guide specifies 100 characters, while its field reference specifies 100 bytes. Offline validation with `asc metadata validate` (7.4.0) accepted the Japanese field and rejected a 101-character control. The longer multilingual drafts keep priority terms first. If a CLI path rejects the byte length, try the complete field in App Store Connect on the web and verify the saved value. If that also rejects it, remove whole terms from the end until the UTF-8 length fits, then record the accepted value for that locale. [Product page guide](https://developer.apple.com/app-store/product-page/) · [App Store Connect field reference](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)

---

## ja

- **App name (30/30)**: `lifelify - 日記・予定・ToDo・習慣・健康・メモ`
- **Subtitle (28/30)**: `カレンダー・買い物リスト・ウィジェット・ロック画面・壁紙`
- **Promotional text (90/170)**: `写真と気分が並ぶ振り返りカレンダー、ロック画面カレンダー壁紙、ホーム画面ウィジェット、習慣の草ヒートマップ、買い物リスト、未来への手紙まで。複数のアプリをこれ1つにまとめられます。`
- **Keywords (99/100)**: `手帳,スケジュール,タスク,カウントダウン,記念日,草,ヒートマップ,写真,地図,手紙,タイムカプセル,体調,睡眠,歩数,振り返り,ライフログ,日記帳,習慣化,やること,アルバム,バレットジャーナル`
- **Description**:

```text
lifelify は、日記・予定・タスク・習慣・買い物リスト・ヘルス記録・メモ・記念日カウントダウンを、1つのアプリにまとめられるオールインワンのライフログアプリです。

【写真・動画の日記とテーマ】
・文章や写真に動画も添えて、その日の声や動きまで記録
・背景色やアクセントカラーを選んで、アプリを自分好みの配色に

【振り返りカレンダー＆思い出マップ】
・日記に添えた写真と気分アイコンが月間カレンダーに並び、1ヶ月をアルバムのように振り返り
・行った場所をタグと写真つきで記録し、世界地図の上から振り返れる「思い出マップ」

【ホーム（Today）＆ウィジェット】
・天気、今日の予定・タスク、メモ、習慣チェック、ヘルスサマリー、日記を1画面に集約
・ホーム画面では予定・習慣・メモ・カウントダウンのウィジェットを利用可能。ロック画面では予定を1行のウィジェットで確認

【ロック画面カレンダー壁紙】
・今月の予定とタスクを iPhone のロック画面壁紙に自動生成
・お気に入りの写真を背景にして、時間を見るついでに1ヶ月の予定をチェック

【カレンダー＆タスク】
・月ビュー・週ビュー・タイムラインで、予定とタスクをわかりやすく整理
・iCloud カレンダーの予定を取り込み、lifelify 内の予定と一緒に表示
・色分けカテゴリで仕事・プライベート・旅行などをひと目で区別

【買い物リスト】
・スーパー、ドラッグストアなどお店ごとにタブ分けして買い忘れを防止
・メモ欄つきで容量や個数も一緒に整理

【習慣トラッカー＆カウントダウン】
・毎日 / 平日だけ / 曜日カスタムなど柔軟なスケジュール設定
・年間の「草」ヒートマップと連続達成日数（ストリーク）で継続を可視化
・旅行や試験、誕生日などのイベントまでの残り日数をカウントダウン

【ヘルスケア＆体調ログ】
・歩数・睡眠ステージ・消費カロリー・体調スコアをグラフで振り返り
・Apple ヘルスケアと連携して日々の調子の傾向を把握

【未来への手紙・共有レター】
・指定した未来の日に届く自分へのタイムカプセルレター
・エンドツーエンド暗号化で安心して送り合える共有レター

複雑な設定やアカウント登録は不要。保存済みの日記・カテゴリ名・タグ名などの記録はユーザーのデータとしてそのまま保持されます。

一部の機能はアプリ内課金の対象となる場合があります。利用規約（Apple標準使用許諾契約）
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium 月額` / `プレミアム機能を1か月利用できます。`
- Yearly: `lifelify Premium 年額` / `プレミアム機能を1年間利用できます。`
- Lifetime: `lifelify Premium 買い切り` / `プレミアム機能を買い切りで利用できます。`

---

## en-US

- **App name (24/30)**: `lifelify – Daily Journal`
- **Subtitle (30/30)**: `Habit Tracker, Calendar & Mood`
- **Promotional text (120/170)**: `Keep photos and videos in your diary, revisit the month through your moods, and see upcoming events on your Lock Screen.`
- **Keywords (100/100)**: `diary,sleep,notes,planner,schedule,widget,lock,screen,wallpaper,shopping,streak,health,photo,map,log`
- **Description**:

```text
lifelify is an all-in-one life log that brings your photo diary, calendar, tasks, habits, shopping list, memos, health summaries, and countdowns together in one app.

Video diary and custom themes
- Add photos and videos to an entry to remember a voice, a place, or a moment in motion.
- Choose the app’s background and accent colors to make the theme your own.

Photo Review Calendar & Memory Map
- See your daily photos and mood icons arranged across a visual monthly calendar
- Save places with tags and photos, then explore everywhere you have been on the world Memory Map

Today Home & Widgets
- Check weather, schedules, tasks, memos, habit check-ins, health stats, and your diary on a single screen
- Add schedule, habit, memo, and countdown widgets to your Home Screen. On the Lock Screen, see your schedule in a single line above the clock.

Lock Screen Calendar Wallpaper
- Automatically render your monthly schedule onto your iPhone Lock Screen wallpaper
- Pair your favorite background photo with color-coded events so your month is visible without opening the app

Calendar & Tasks
- View events and tasks in Month, Week, and Timeline layouts
- View events from your iCloud calendars alongside your lifelify schedule and organize everything with custom color categories

Shopping List by Store
- Group items by store (grocery, pharmacy, stationery) with notes for quantities and reminders

Habit Tracker & Countdowns
- Track daily, weekday, or custom schedules with a color-coded annual activity map
- Build momentum with streaks, completion rates, and countdowns to trips, exams, or birthdays

Health & Sleep Trends
- Review steps, sleep stages, active energy, and daily condition scores in clean charts powered by Apple Health

Letters to the Future & Shared Letters
- Seal time-capsule letters to your future self for any date
- Send end-to-end encrypted shared letters to friends or family

No account required to get started. Your saved diary text, category names, tags, and personal records are never translated or overwritten by the app.

Some features may require an in-app purchase. Terms of Use (Apple Standard EULA)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium Monthly` / `Unlock premium features for one month.`
- Yearly: `lifelify Premium Yearly` / `Unlock premium features for one year.`
- Lifetime: `lifelify Premium Lifetime` / `Unlock Premium with a one-time purchase.`

---

## ko

- **App name (29/30)**: `lifelify - 일기·일정·할 일·습관·건강·메모`
- **Subtitle (22/30)**: `캘린더·장보기 목록·위젯·잠금 화면 배경`
- **Promotional text (90/170)**: `사진 회고 캘린더, 잠금 화면 달력 배경, 습관 잔디 히트맵, 장보기 목록, 위젯, 건강 요약, 미래로의 편지까지. 여러 앱을 lifelify 하나로 정리하세요.`
- **Keywords (95/100)**: `다이어리,체크리스트,감정기록,수면기록,만보기,기념일,카운트다운,라이프로그,타임캡슐,불릿저널,달력,잔디,사진첩,여행지도,생활기록,루틴,하루기록,장바구니,디데이,목표관리,편지`
- **Description**:

```text
lifelify는 일기, 일정, 할 일, 습관, 장보기 목록, 메모, 건강 기록, 기념일 카운트다운을 한곳에 모으는 올인원 라이프로그 앱입니다.

사진·동영상 일기와 앱 테마
- 사진에 동영상도 곁들여 그날의 목소리와 움직임을 함께 기록하세요.
- 배경색과 강조색을 골라 나만의 앱 테마를 만들 수 있습니다.

사진 회고 캘린더 & 추억 지도
- 매일의 대표 사진과 기분 아이콘이 월간 캘린더에 한눈에 펼쳐집니다
- 방문한 장소를 사진·태그와 함께 기록하고 세계 지도 위에서 추억을 되돌아볼 수 있습니다

홈(Today) & 위젯
- 날씨, 오늘의 일정과 할 일, 메모, 습관 체크, 건강 요약, 일기를 한 화면에서 확인
- 홈 화면에는 일정, 습관, 메모, 카운트다운 위젯을 추가하고, 잠금 화면에서는 시계 위에 한 줄로 일정을 확인하세요

잠금 화면 캘린더 배경화면
- 한 달 일정이 담긴 달력을 iPhone 잠금 화면 배경으로 자동 생성
- 좋아하는 사진 위에 색상별 일정 캘린더를 올려 한눈에 일정을 파악

캘린더 & 할 일
- 월간, 주간, 타임라인 보기로 일정과 할 일을 체계적으로 정리
- iCloud 캘린더 연동 및 색상별 카테고리로 깔끔하게 구분

매장별 장보기 목록
- 마트, 드럭스토어 등 매장별로 탭을 나누어 필요한 물건과 메모를 깔끔하게 관리

습관 트래커 & 디데이 카운트다운
- 매일, 평일, 원하는 요일 설정과 연간 잔디 히트맵으로 꾸준함을 시각화
- 연속 달성 기록(스트릭)과 여행·시험·생일까지 남은 일수 관리

건강 요약 & 미래로의 편지
- 걸음 수, 수면 단계, 활동 에너지, 컨디션 추이를 그래프로 간편하게 확인
- 미래의 나에게 보내는 타임캡슐 편지와 종단간 암호화 공유 편지 지원

복잡한 가입 없이 바로 시작할 수 있으며, 저장된 본문·카테고리명·태그명 등 개인 기록은 앱이 번역하거나 덮어쓰지 않습니다.

일부 기능은 앱 내 구입이 필요할 수 있습니다. 이용 약관(Apple 표준 사용권 계약)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium 월간` / `프리미엄 기능을 1개월 동안 사용할 수 있습니다.`
- Yearly: `lifelify Premium 연간` / `프리미엄 기능을 1년 동안 사용할 수 있습니다.`
- Lifetime: `lifelify Premium 평생` / `한 번의 구매로 프리미엄 기능을 사용할 수 있습니다.`

---

## zh-Hans

- **App name (25/30)**: `lifelify - 日记・日程・待办・习惯・健康`
- **Subtitle (18/30)**: `购物清单、小组件、锁屏壁纸与回忆地图`
- **Promotional text (59/170)**: `照片回顾日历、锁屏壁纸日历、主屏小组件、习惯打卡热力图、购物清单、健康睡眠趋势与写给未来的信，把多个常用应用合而为一。`
- **Keywords (92/100)**: `倒数日,备忘录,打卡,手账,日历,情绪记录,睡眠记录,纪念日,时间胶囊,步数统计,相册,旅行足迹,心情日历,每日计划,生活记录,热力图,生日倒数,未来信件,运动记录,任务管理,行程安排`
- **Description**:

```text
lifelify 是一款将照片日记、日程、待办、习惯打卡、购物清单、备忘录、健康摘要与倒数日整合在一起的一站式生活记录应用。

视频日记与个性主题
- 在日记里添加照片和视频，留下当天的声音与画面。
- 自选背景色和强调色，搭配喜欢的应用主题。

照片回顾日历与回忆地图
- 每日精选照片与心情图标自动排布在月历视图中，整月回忆一目了然
- 为日记添加地点、标签与照片，在世界地图上重温去过的每一处地方

今日首页与桌面小组件
- 在同一页面轻松查看天气、今日日程、待办、备忘、习惯打卡、健康数据与日记
- 在主屏幕添加日程、习惯、备忘录和倒计时小组件，也能在锁定屏幕的时钟上方用单行小组件查看日程

锁屏壁纸日历
- 自动将整月日程渲染到 iPhone 锁屏壁纸上
- 搭配喜爱的背景照片与彩色分类标签，点亮屏幕即可掌握全月安排

日程日历与待办管理
- 支持月视图、周视图与时间轴视图，并可同步 iCloud 日历
- 自定义彩色分类，清晰区分工作、生活、旅行与学习安排

按店铺分组的购物清单
- 按超市、药妆店、文具店等分组管理购物项与备注，买东西不再遗漏

习惯追踪与倒数日
- 灵活设置每日、工作日或自定义周期，用年度打卡热力图直观呈现坚持成果
- 记录连续达成天数、完成率以及旅行、考试、生日的倒数日

健康趋势与写给未来的信
- 结合 Apple 健康展示步数、睡眠阶段与活动能量图表
- 支持写给未来自己的时间胶囊信件，以及端到端加密的亲友共享信件

无需繁琐注册即可开始使用。已保存的日记正文、分类名、标签名和个人数据均由你掌控，不会被应用翻译或覆盖。

部分功能可能需要 App 内购买。使用条款（Apple 标准许可协议）
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium 月度` / `解锁 1 个月高级功能。`
- Yearly: `lifelify Premium 年度` / `解锁 1 年高级功能。`
- Lifetime: `lifelify Premium 终身` / `一次购买即可解锁高级功能。`

---

## zh-Hant

- **App name (25/30)**: `lifelify - 日記・行程・待辦・習慣・健康`
- **Subtitle (19/30)**: `行事曆、購物清單、小工具與鎖定畫面桌布`
- **Promotional text (65/170)**: `照片回顧日曆、鎖定畫面桌布日曆、主畫面小工具、習慣打卡熱力圖、購物清單、健康睡眠趨勢與寫給未來的信，將多個常用 App 合而為一。`
- **Keywords (93/100)**: `倒數日,備忘錄,打卡,手帳,日曆,心情紀錄,睡眠紀錄,紀念日,時間膠囊,步數,相簿,旅遊足跡,回憶地圖,每日計畫,生活紀錄,熱力圖,生日倒數,未來信,運動紀錄,任務管理,情緒追蹤,記事本`
- **Description**:

```text
lifelify 是一款結合照片日記、行程、待辦、習慣打卡、購物清單、備忘錄、健康摘要與倒數日的一站式生活紀錄 App。

影片日記與個人化主題
- 在日記中加入照片與影片，留下當天的聲音和畫面。
- 自選背景色與強調色，搭配喜歡的 App 主題。

照片回顧日曆與回憶地圖
- 每日精選照片與心情圖示自動排布在月曆中，整個月的回憶一目了然
- 為日記加上地點、標籤與照片，在世界地圖上重溫去過的每個地方

今日首頁與桌面小工具
- 在單一畫面快速掌握天氣、今日行程、待辦、備忘、習慣打卡、健康數據與日記
- 在主畫面加入行程、習慣、備忘錄和倒數計時小工具，也能在鎖定畫面的時鐘上方用單行小工具查看行程

鎖定畫面桌布日曆
- 自動將整月行程繪製到 iPhone 鎖定畫面桌布上
- 搭配喜歡的照片與彩色分類，點亮螢幕就能掌握整個月份的安排

行事曆與待辦管理
- 支援月檢視、週檢視與時間軸，並可同步 iCloud 行事曆
- 透過自訂彩色分類清楚區分工作、生活、旅行與學習

依店家分類的購物清單
- 依超市、藥妝店、文具雜貨等店家分組管理待買項目與備註，採買不遺漏

習慣追蹤與倒數日
- 彈性設定每日、平日或自訂週期，以年度打卡熱力圖呈現累積成果
- 追蹤連續達成天數、完成率與旅行、考試、生日的倒數計時

健康趨勢與寫給未來的信
- 整合 Apple 健康呈現步數、睡眠階段與活動能量圖表
- 支援寄給未來自己的時間膠囊信件，以及端對端加密的親友共享信件

無需繁瑣註冊即可立刻開始。已儲存的日記內容、分類名稱、標籤名稱與個人資料皆完整保留，不會被 App 翻譯或覆寫。

部分功能可能需要 App 內購買。使用條款（Apple 標準授權協議）
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium 月訂閱` / `解鎖 1 個月進階功能。`
- Yearly: `lifelify Premium 年訂閱` / `解鎖 1 年進階功能。`
- Lifetime: `lifelify Premium 終身` / `一次購買即可解鎖進階功能。`

---

## de-DE

- **App name (30/30)**: `lifelify – Tagebuch & Kalender`
- **Subtitle (25/30)**: `Gewohnheiten und Aufgaben`
- **Promotional text (144/170)**: `Halte einen Moment als Video im Tagebuch fest, finde besuchte Orte auf der Karte wieder und sieh deine nächsten Termine auf dem Sperrbildschirm.`
- **Keywords (99/100)**: `Planer,Notizen,Einkaufsliste,Schlaf,Schritte,Countdown,Fotos,Stimmung,Routinen,Erinnerungen,Termine`
- **Description**:

```text
Was hast du unterwegs entdeckt? Halte den Moment mit Fotos, Videos und einer kurzen Notiz im Tagebuch fest. Im Monatskalender findest du Tage anhand deiner Bilder und Stimmungen wieder. Auf der Karte zeigen dir deine Einträge, wo du schon warst.

Plane deinen Alltag mit farbigen Terminen, Aufgaben und Einkaufslisten für jeden Laden. Sieh deine iCloud-Kalender zusammen mit deinen eigenen Terminen an. Auf dem Home-Bildschirm zeigen dir Widgets deine Termine, Gewohnheiten, Notizen und Countdowns. Auf dem Sperrbildschirm kannst du deinen Terminplan in einer Zeile über der Uhr anzeigen oder einen Kalender als Hintergrund verwenden.

Lege fest, an welchen Tagen du einer Gewohnheit nachgehen möchtest. Die Jahresansicht zeigt dir, wie regelmäßig du drangeblieben bist. Verfolge Schritte und Schlaf mit Apple Health oder zähle die Tage bis zur nächsten Reise.

Wähle Hintergrund- und Akzentfarbe für dein eigenes App-Design. Schreib deinem zukünftigen Ich einen Brief oder verschicke Ende-zu-Ende-verschlüsselte Briefe an Menschen, die dir wichtig sind.

Einige Funktionen können einen In-App-Kauf erfordern. Nutzungsbedingungen (Apple-Standardlizenz)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium monatlich` / `Premium-Funktionen für einen Monat nutzen.`
- Yearly: `lifelify Premium jährlich` / `Premium-Funktionen für ein Jahr nutzen.`
- Lifetime: `lifelify Premium dauerhaft` / `Premium dauerhaft per Einmalkauf nutzen.`

---

## fr-FR

- **App name (28/30)**: `lifelify – Journal et agenda`
- **Subtitle (26/30)**: `Habitudes, tâches et santé`
- **Promotional text (147/170)**: `Gardez une courte vidéo dans votre journal, retrouvez une journée grâce à vos photos et consultez vos prochains rendez-vous sur l’écran verrouillé.`
- **Keywords (99/100)**: `calendrier,humeur,sommeil,photos,souvenirs,notes,courses,routine,objectifs,compte,rebours,pas,carte`
- **Description**:

```text
Une balade, un repas entre amis, un détail à retenir : gardez-en une photo ou une vidéo dans votre journal. Parcourez les images et les humeurs du mois dans le calendrier, ou touchez un lieu sur la carte pour retrouver vos souvenirs.

Réunissez vos rendez-vous, vos tâches et les événements de vos calendriers iCloud. Attribuez une couleur à chaque catégorie et préparez une liste de courses par magasin. Ajoutez à l’écran d’accueil des widgets pour vos rendez-vous, habitudes, notes et comptes à rebours. Sur l’écran verrouillé, affichez votre programme sur une ligne au-dessus de l’heure ou utilisez le calendrier comme fond d’écran.

Choisissez les jours où vous souhaitez pratiquer une habitude et suivez vos progrès sur une grille annuelle. Avec votre accord, l’app Santé fournit vos pas et vos données de sommeil. Un compte à rebours vous rappelle le temps qui vous sépare d’une date importante.

Personnalisez le thème avec vos couleurs de fond et d’accent préférées. Écrivez une lettre à votre futur vous ou échangez des lettres chiffrées de bout en bout avec vos proches.

Certaines fonctions peuvent nécessiter un achat intégré. Conditions d’utilisation (contrat de licence standard d’Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium mensuel` / `Les fonctions Premium pendant un mois.`
- Yearly: `lifelify Premium annuel` / `Les fonctions Premium pendant un an.`
- Lifetime: `lifelify Premium à vie` / `Les fonctions Premium en un seul achat.`

---

## es-ES

- **App name (30/30)**: `lifelify – Diario y calendario`
- **Subtitle (23/30)**: `Hábitos, tareas y salud`
- **Promotional text (125/170)**: `Guarda vídeos en tu diario, revive el mes a través de tus fotos y consulta los próximos eventos desde la pantalla de bloqueo.`
- **Keywords (99/100)**: `agenda,planificador,compras,notas,sueño,pasos,recuerdos,fotos,rutinas,ánimo,cuenta,atrás,metas,mapa`
- **Description**:

```text
Guarda una foto, un vídeo y unas palabras para recordar qué hizo especial el día. El calendario reúne tus fotos y estados de ánimo del mes. En el mapa puedes volver a los lugares que has guardado en el diario.

Organiza los eventos y las tareas por colores, consulta tus calendarios de iCloud y prepara una lista de la compra para cada tienda. Añade widgets de agenda, hábitos, notas y cuenta atrás a la pantalla de inicio. En la pantalla de bloqueo, consulta tu agenda en una línea sobre el reloj o usa el calendario como fondo de pantalla.

Elige los días que quieres dedicar a cada hábito y sigue tus rachas en el mapa de actividad anual. Revisa tus pasos y tu sueño con la app Salud, o inicia una cuenta atrás para un viaje o un cumpleaños.

Personaliza el tema de la app con tus colores de fondo y de acento favoritos. Escribe una carta a tu yo del futuro o intercambia cartas con cifrado de extremo a extremo con tus seres queridos.

Algunas funciones pueden requerir una compra dentro de la app. Condiciones de uso (licencia estándar de Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium mensual` / `Funciones Premium durante un mes.`
- Yearly: `lifelify Premium anual` / `Funciones Premium durante un año.`
- Lifetime: `lifelify Premium de por vida` / `Funciones Premium con un solo pago.`

---

## es-MX

- **App name (26/30)**: `lifelify – Diario y agenda`
- **Subtitle (27/30)**: `Hábitos, pendientes y salud`
- **Promotional text (126/170)**: `Guarda fotos y videos en tu diario, recuerda cómo te sentiste cada día y consulta tu próxima cita desde la pantalla bloqueada.`
- **Keywords (100/100)**: `notas,sueño,compras,metas,fotos,gratitude,memories,routine,checklist,steps,goals,todo,countdown,bujo`
- **Description**:

```text
Guarda tus fotos, videos y recuerdos en un diario personal. Abre el calendario para ver las fotos y los estados de ánimo del mes o recorre en el mapa los lugares que visitaste.

Organiza tus citas y pendientes por color, consulta tus calendarios de iCloud y lleva una lista del súper para cada tienda. Agrega widgets a la pantalla de inicio para ver tus próximos eventos, registrar hábitos o consultar notas. También puedes usar tu calendario como fondo de la pantalla bloqueada.

Elige los días de cada hábito y revisa tus rachas a lo largo del año. Consulta tus pasos y tus horas de sueño con los datos de la app Salud. Lleva la cuenta regresiva para un viaje o un cumpleaños.

Personaliza los colores de la app, escribe una carta para abrirla en el futuro o intercambia cartas con tu familia y amistades con cifrado de extremo a extremo.

Algunas funciones requieren una compra dentro de la app. Condiciones de uso (licencia estándar de Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium mensual` / `Accede a las funciones Premium durante un mes.`
- Yearly: `lifelify Premium anual` / `Accede a las funciones Premium durante un año.`
- Lifetime: `lifelify Premium de por vida` / `Desbloquea las funciones Premium con un solo pago.`

---

## pt-BR

- **App name (30/30)**: `lifelify – Diário e calendário`
- **Subtitle (24/30)**: `Hábitos, tarefas e saúde`
- **Promotional text (109/170)**: `Guarde vídeos no diário, relembre o mês pelas fotos e veja os próximos compromissos direto na tela bloqueada.`
- **Keywords (99/100)**: `agenda,rotina,compras,notas,sono,passos,fotos,humor,lembranças,metas,contagem,regressiva,lista,mapa`
- **Description**:

```text
Uma foto, um vídeo ou uma frase já contam a história do dia. Veja suas fotos e seu humor no calendário do mês e reencontre no mapa os lugares que você registrou no diário.

Organize os compromissos e as tarefas por cor, veja os eventos dos seus calendários do iCloud e faça uma lista de compras para cada loja. Na Tela de Início, adicione widgets de agenda, hábitos, notas e contagem regressiva. Na Tela Bloqueada, veja sua agenda em uma linha acima do relógio ou use o calendário como imagem de fundo.

Escolha os dias de cada hábito e veja sua constância no mapa de atividade anual. Consulte seus passos e seu sono com dados do app Saúde. Para uma viagem ou um aniversário, acompanhe a contagem regressiva.

Personalize o tema do app escolhendo as cores de fundo e de destaque. Escreva uma carta para o seu eu do futuro ou troque cartas com pessoas queridas usando criptografia de ponta a ponta.

Alguns recursos podem exigir uma compra no app. Termos de uso (licença padrão da Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium mensal` / `Use os recursos Premium por um mês.`
- Yearly: `lifelify Premium anual` / `Use os recursos Premium por um ano.`
- Lifetime: `lifelify Premium vitalício` / `Recursos Premium em uma única compra.`

---

## th

- **App name (24/30)**: `lifelify ไดอารีและปฏิทิน`
- **Subtitle (25/30)**: `ติดตามนิสัย งาน และสุขภาพ`
- **Promotional text (99/170)**: `เก็บคลิปวิดีโอไว้ในไดอารี ย้อนดูภาพและความรู้สึกของแต่ละวันบนปฏิทิน แล้วเช็กนัดหมายได้จากหน้าจอล็อก`
- **Keywords (98/100)**: `นัดหมาย,จดบันทึก,การนอน,นับถอยหลัง,อารมณ์,นับก้าว,ความทรงจำ,รายการซื้อของ,วิดเจ็ต,วันครบรอบ,รูปภาพ`
- **Description**:

```text
จดเรื่องที่อยากจำ แนบรูปหรือวิดีโอ และบันทึกความรู้สึกของวันนั้น เปิดปฏิทินเพื่อย้อนดูเรื่องราวตลอดเดือน หรือเลือกหมุดบนแผนที่เพื่อกลับไปดูสถานที่ที่เคยบันทึกไว้

แยกสีนัดหมายและงานตามหมวดหมู่ ดูกิจกรรมจากปฏิทิน iCloud ร่วมกับแผนของคุณ และทำรายการซื้อของแยกตามร้าน เพิ่มวิดเจ็ตตารางนัดหมาย นิสัย โน้ต และการนับถอยหลังบนหน้าจอโฮม ส่วนบนหน้าจอล็อก คุณดูนัดหมายในวิดเจ็ตแบบบรรทัดเดียวเหนือนาฬิกา หรือตั้งปฏิทินเป็นภาพพื้นหลังได้

เลือกวันที่จะทำแต่ละนิสัย แล้วติดตามความสม่ำเสมอผ่านตารางสีตลอดปี ดูจำนวนก้าวและข้อมูลการนอนจากแอปสุขภาพ หรือนับถอยหลังถึงวันเดินทางและวันเกิด

ปรับธีมของแอปด้วยสีพื้นหลังและสีเน้นที่ชอบ เขียนจดหมายถึงตัวเองในอนาคต หรือส่งจดหมายถึงคนสำคัญโดยเข้ารหัสตั้งแต่ต้นทางถึงปลายทาง

บางฟีเจอร์อาจต้องซื้อภายในแอป ข้อกำหนดการใช้งาน (ข้อตกลงสิทธิ์ใช้งานมาตรฐานของ Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium รายเดือน` / `ใช้ฟีเจอร์ Premium เป็นเวลา 1 เดือน`
- Yearly: `lifelify Premium รายปี` / `ใช้ฟีเจอร์ Premium เป็นเวลา 1 ปี`
- Lifetime: `lifelify Premium ตลอดชีพ` / `ซื้อครั้งเดียวเพื่อใช้ฟีเจอร์ Premium`

---

## it

- **App name (30/30)**: `lifelify – Diario e calendario`
- **Subtitle (27/30)**: `Abitudini, impegni e salute`
- **Promotional text (125/170)**: `Conserva un video nel diario, rivivi il mese attraverso le foto e consulta i tuoi prossimi impegni dalla schermata di blocco.`
- **Keywords (99/100)**: `agenda,widget,spesa,note,sonno,passi,foto,ricordi,umore,routine,conto,rovescia,obiettivi,promemoria`
- **Description**:

```text
Una foto, un video e poche righe per ritrovare i momenti di una giornata. Rivedi le immagini e gli stati d’animo nel calendario del mese, oppure esplora sulla mappa i luoghi che hai salvato nel diario.

Organizza eventi e attività per colore, affianca gli appuntamenti dei tuoi calendari iCloud e prepara una lista della spesa per ogni negozio. Aggiungi alla schermata Home i widget per impegni, abitudini, note e conto alla rovescia. Sulla schermata di blocco puoi vedere gli impegni su una riga sopra l’orologio o impostare il calendario come sfondo.

Scegli i giorni da dedicare a ogni abitudine e segui i tuoi progressi sulla griglia annuale. Con l’app Salute puoi rivedere passi e sonno. Per un compleanno o un viaggio, avvia un conto alla rovescia.

Personalizza il tema scegliendo il colore di sfondo e quello dei dettagli. Scrivi una lettera da rileggere in futuro o scambia lettere con i tuoi cari usando la crittografia end-to-end.

Alcune funzioni possono richiedere un acquisto in-app. Condizioni d’uso (licenza standard Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium mensile` / `Funzioni Premium per un mese.`
- Yearly: `lifelify Premium annuale` / `Funzioni Premium per un anno.`
- Lifetime: `lifelify Premium a vita` / `Funzioni Premium con un solo acquisto.`

---

## vi

- **App name (26/30)**: `lifelify – Nhật ký và lịch`
- **Subtitle (30/30)**: `Thói quen, công việc, sức khỏe`
- **Promotional text (102/170)**: `Lưu video vào nhật ký, nhìn lại cả tháng qua ảnh và cảm xúc, rồi xem lịch hẹn ngay trên màn hình khóa.`
- **Keywords (98/100)**: `ghi chú,kế hoạch,giấc ngủ,cảm xúc,đếm ngược,mua sắm,bước chân,kỷ niệm,mục tiêu,ảnh,nhắc nhở,bản đồ`
- **Description**:

```text
Lưu ảnh, video và vài dòng nhật ký để nhớ điều khiến hôm nay trở nên đặc biệt. Xem lại ảnh và cảm xúc trên lịch tháng, hoặc chạm vào một địa điểm trên bản đồ để tìm những kỷ niệm ở đó.

Dùng màu sắc để phân loại sự kiện và việc cần làm, xem lịch iCloud cùng với lịch của bạn và lập danh sách mua sắm theo từng cửa hàng. Thêm tiện ích lịch trình, thói quen, ghi chú và đếm ngược vào Màn hình chính. Trên Màn hình khóa, bạn có thể xem lịch trình trong tiện ích một dòng phía trên đồng hồ hoặc đặt lịch tháng làm hình nền.

Chọn những ngày bạn muốn duy trì mỗi thói quen và xem tiến độ trên biểu đồ nhiệt cả năm. Theo dõi số bước, giấc ngủ từ ứng dụng Sức khỏe hoặc đếm ngược đến chuyến đi tiếp theo.

Tùy chỉnh giao diện bằng màu nền và màu nhấn yêu thích. Viết thư cho chính mình trong tương lai hoặc trao đổi thư được mã hóa đầu cuối với người thân.

Một số tính năng có thể yêu cầu mua trong ứng dụng. Điều khoản sử dụng (thỏa thuận cấp phép tiêu chuẩn của Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium hằng tháng` / `Dùng tính năng Premium trong một tháng.`
- Yearly: `lifelify Premium hằng năm` / `Dùng tính năng Premium trong một năm.`
- Lifetime: `lifelify Premium trọn đời` / `Mua một lần để dùng các tính năng Premium.`

---

## id

- **App name (30/30)**: `lifelify – Jurnal dan Kalender`
- **Subtitle (27/30)**: `Kebiasaan, Tugas, Kesehatan`
- **Promotional text (126/170)**: `Simpan video di jurnal, kenang sebulan lewat foto dan suasana hati, lalu lihat jadwal berikutnya langsung dari Layar Terkunci.`
- **Keywords (97/100)**: `agenda,catatan,belanja,tidur,langkah,foto,kenangan,rutinitas,tujuan,hitung,mundur,pengingat,surat`
- **Description**:

```text
Simpan foto, video, dan cerita singkat untuk mengingat momen yang mewarnai hari Anda. Lihat kembali foto dan suasana hati di kalender bulanan, atau temukan kenangan lewat tempat yang Anda tandai di peta.

Bedakan acara dan tugas dengan warna, tampilkan kalender iCloud bersama jadwal Anda, dan buat daftar belanja untuk tiap toko. Tambahkan widget jadwal, kebiasaan, memo, dan hitung mundur ke Layar Utama. Di Layar Terkunci, lihat jadwal dalam satu baris di atas jam atau gunakan kalender sebagai wallpaper.

Pilih hari untuk menjalankan setiap kebiasaan dan lihat konsistensi Anda dalam petak berwarna sepanjang tahun. Tinjau langkah dan tidur melalui app Kesehatan atau hitung mundur menuju ulang tahun dan perjalanan berikutnya.

Sesuaikan tema dengan warna latar dan aksen favorit. Tulis surat untuk diri sendiri di masa depan atau bertukar surat dengan orang terkasih menggunakan enkripsi menyeluruh.

Beberapa fitur mungkin memerlukan pembelian dalam aplikasi. Ketentuan penggunaan (perjanjian lisensi standar Apple)
https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
```

- **Support URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Privacy URL**: `https://inazumimakoto.github.io/lifelog-support/`
- **Subscription Group Display Name**: `lifelify Premium`

IAP:

- Monthly: `lifelify Premium Bulanan` / `Gunakan fitur Premium selama satu bulan.`
- Yearly: `lifelify Premium Tahunan` / `Gunakan fitur Premium selama satu tahun.`
- Lifetime: `lifelify Premium Seumur Hidup` / `Akses fitur Premium dengan sekali beli.`
