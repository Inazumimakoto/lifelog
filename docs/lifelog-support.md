# lifelify-support

## lifelify プライバシーポリシー
最終更新日：2026年12月1日

このプライバシーポリシーは、個人開発アプリ「lifelify」（以下、「本アプリ」）におけるユーザー情報の取り扱いについて説明するものです。本アプリをご利用いただく前に、本ポリシーをよくお読みください。

## 1. 開発者情報
開発者：MAKOTO INAZUMI（個人開発）
お問い合わせ：inazumimakoto@gmail.com

## 2. 収集する情報と利用目的

本アプリは、ユーザーがアプリ内で入力・操作した情報を、以下の目的で端末内に保存します。

### (1) ライフログデータ
・予定、タスク
・習慣（ハビット）の設定と達成状況
・日記の本文、気分アイコン、タグ、場所など
・メモ
・記念日、カウントダウンの対象日

**利用目的：**
・ユーザーの予定管理、タスク管理、日々の記録のため
・習慣の達成状況や連続日数（ストリーク）の表示のため
・記念日の残り日数表示のため

これらのデータはすべて端末内に保存され、開発者のサーバー等には送信されません。

### (2) ヘルスケアデータ（HealthKit）

本アプリは、ユーザーが許可した場合に限り、Apple の HealthKit を通じて以下の情報を読み取ります。
・歩数
・睡眠時間
・消費カロリー　など

**利用目的：**
・今日タブおよびヘルスタブにおけるヘルスサマリーの表示
・最近の体調の傾向を簡単に振り返るための統計表示

本アプリは HealthKit のデータを外部サーバーへ送信したり、第三者に提供したりしません。また、広告配信やユーザーのプロファイリングの目的で利用することもありません。

### (3) カレンダーデータ（EventKit）

本アプリは、ユーザーが許可した場合に限り、iOS のカレンダー（iCloud カレンダー等）から予定情報を読み取ります。

**利用目的：**
・「ホーム」タブおよび「カレンダー」タブにおいて、外部カレンダーの予定を lifelify 内の予定と合わせて表示するため
・lifelify 内でカテゴリや色を付けて見やすくするため

カレンダーのデータは読み取り専用であり、本アプリから外部カレンダーに予定を書き込むことはありません。また、カレンダーデータを開発者のサーバー等に送信することもありません。

### (4) 位置情報

本アプリは、ユーザーが許可した場合に、現在地周辺の天気の表示や日記への場所の記録に位置情報を利用します。

**利用目的：**
・Apple の WeatherKit で現在地周辺の天気を取得するため
・日記に現在地の地名を記録し、思い出を振り返りやすくするため

日記に追加した場所は端末内に保存されます。開発者のサーバー等に送信されることはありません。

### (5) 生体認証（Face ID / Touch ID）

アプリロックを有効にすると、Face ID または Touch ID でアプリのロックを解除できます。日記やメモを開く際に本人確認を求める設定でも、同じ認証方法を利用します。

**利用目的：**
・アプリの起動時や、保護された日記・メモを開く際の本人確認

生体認証データは Apple の Secure Enclave で処理され、本アプリが生体情報そのものにアクセスすることはありません。認証の成功・失敗の結果のみを受け取ります。

## 3. データの保存場所と保存期間

### 基本機能（日記、タスク、習慣、メモなど）

日記本文、予定、タスクなどの基本機能の記録は端末内に保存します。日記の写真・動画については、iCloudへの保存を有効にすると、ユーザー自身のプライベートなiCloudストレージにも保存されます。

・日記の内容、気分、写真・動画
・タスクや予定
・習慣の記録
・メモ
・カウントダウン/記念日

**これらのデータは開発者のサーバーに送信されることは一切ありません。** したがって、開発者がユーザーの日記やタスクの内容を閲覧することは技術的に不可能です。

ユーザーがアプリを削除した場合、端末内に保存されている本アプリのデータは原則として削除されます（同期済みの写真・動画や、iOS・iCloud が管理するバックアップは残る場合があります）。

## 4. 第三者への提供

本アプリは、ユーザー情報を第三者に販売、貸与、共有することはありません。
法令に基づく開示要請があった場合を除き、開発者から第三者に個人情報を提供することはありません。

## 5. 外部サービス・解析ツールについて

本アプリは、現時点で開発者独自のサーバーや外部の解析ツール（アクセス解析、広告SDK等）を利用していません。
Apple が提供する TestFlight や App Store を通じて収集されるクラッシュログや統計情報については、Apple のプライバシーポリシーに従って取り扱われます。

### 「大切な人への手紙」機能（Firebase利用）

本アプリの「大切な人への手紙」機能では、Firebase（Google提供のクラウドサービス）を利用して友達同士で手紙を送り合います。

**収集・保存されるデータ：**
- Apple IDを使用したサインイン情報（Firebase Authentication）
- ユーザーが設定した表示名と絵文字アイコン
- 手紙の本文および添付写真（**暗号化済み**）
- 友達関係（ペアリング）の情報
- 手紙のプッシュ通知を届けるための FCM トークンと、通知に使用する優先言語コード

> ⚠️ **重要：手紙の内容は開発者にも読めません**
>
> 手紙の本文と写真は「エンドツーエンド暗号化（E2EE）」により保護されています。暗号化に必要な秘密鍵はユーザーの端末内にのみ保存され、サーバーには送信されません。そのため、**開発者やGoogle（Firebase）を含む第三者がサーバー上の手紙の内容を復号して閲覧することは技術的に不可能**です。

**その他の安全対策：**
- 手紙は受信者が開封しローカルに保存された後、サーバーから自動削除されます
- 友達関係は双方の同意がなければ成立しません

**利用目的：**
- 友達同士で手紙を送受信するため
- 指定した日時に手紙を配信するため
- 手紙到着のプッシュ通知を送信するため

Firebase のプライバシーポリシーについては、Google のプライバシーポリシー（https://policies.google.com/privacy）をご確認ください。

### AI分析機能の廃止

現在のバージョンでは、日記のAI採点、期間を指定したAI分析、AI分析用データの書き出しを提供していません。通常の日記の記録や保存済みデータは引き続き利用できます。公開済みの旧版には、AI分析機能が残る場合があります。

## 6. 権限の変更・データの管理

・HealthKit、カレンダー、位置情報、Face ID のアクセス権限は、iOS の「設定」アプリからいつでも変更・取り消しができます。
・本アプリ内のデータを削除したい場合は、アプリ内の削除機能をご利用いただくか、アプリ自体を端末から削除してください。

## 7. プライバシーポリシーの変更

本ポリシーの内容は、必要に応じて変更される場合があります。重要な変更がある場合は、App Store 上の説明文や本アプリ内のお知らせ等を通じてお知らせします。最新版のプライバシーポリシーは、開発者が指定する Web ページ上で確認できます。

## 8. アプリ内課金・サブスクリプション

アプリ内での購入は App Store が Apple Account を通じて管理します。月額・年額プランは解約するまで自動更新されます。管理・解約するには、iPhone の「設定」で自分の名前をタップし、「サブスクリプション」から lifelify を選んでください。買い切りプランは一度のお支払いで利用できます。[利用規約（Apple 標準使用許諾契約）](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## 9. お問い合わせ先

本ポリシーに関するご質問やお問い合わせがある場合は、以下の連絡先までご連絡ください。

メールアドレス：inazumimakoto@gmail.com

---

# Multilingual Support / Privacy Summary

Updated December 1, 2026. The full Japanese policy appears above.

日本語 (`ja`) · English (`en`) · 한국어 (`ko`) · 简体中文 (`zh-Hans`) · 繁體中文 (`zh-Hant`) · Deutsch (`de`) · Français (`fr`) · Español (`es`) · Português (Brasil) (`pt-BR`) · ไทย (`th`) · Italiano (`it`) · Tiếng Việt (`vi`) · Bahasa Indonesia (`id`)

## English

lifelify is a personal life log app for diary entries, schedules, tasks, habits, health summaries, anniversaries, widgets, lock screen calendar images, and letters.

Most app data is stored locally on your device. Diary text, tasks, schedules, habits, memos, anniversaries, location records saved in diaries, categories, and tags are not translated or overwritten by the app.

If you enable diary media sync, your diary photos and videos are saved in your private iCloud storage. Synced files and backups can remain after you delete the app.

With your permission, lifelify can read HealthKit data such as steps, sleep, and calories to display summaries. It does not write health data, sell health data, use health data for advertising, or send HealthKit data to third parties.

With your permission, lifelify can read iOS Calendar events to display them inside the app. It does not write to your external calendars.

Location access is used to show weather and, when you choose to save it, to attach place information to diary entries.

You can use Face ID or Touch ID to unlock lifelify and open protected diary entries and memos. Biometric data is handled by Apple and is not accessible to lifelify.

The shared letter feature uses Firebase Authentication, Firestore, Storage, and Cloud Functions. Letter content and attached photos are end-to-end encrypted before upload. The private keys stay on user devices, so the developer and Firebase cannot read letter contents. Firebase also stores account metadata such as display name, emoji, friend pairings, FCM token, and preferred language code for notifications.

This version does not include AI diary scoring, AI analysis over a selected period, or data export for AI analysis. You can continue writing diaries and using your saved data. Previously released versions may still include the AI analysis features.

To manage permissions, open the iOS Settings app and change Health, Calendar, Location, Notifications, or Face ID access. For account or support requests, email inazumimakoto@gmail.com.

### In-app purchases and subscriptions

The App Store manages purchases through your Apple Account. Monthly and yearly plans renew automatically until canceled. To manage or cancel a plan on iPhone, open Settings, tap your name, then tap Subscriptions. Lifetime access is a one-time purchase. [Terms of Use (Apple Standard EULA)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## 한국어

lifelify는 일기, 일정, 할 일, 습관, 건강 요약, 기념일, 위젯, 잠금 화면 캘린더, 편지를 관리하는 개인 라이프로그 앱입니다.

대부분의 데이터는 기기 안에 저장됩니다. 일기 본문, 작업, 일정, 습관, 메모, 기념일, 일기에 저장한 위치, 카테고리, 태그는 앱이 번역하거나 덮어쓰지 않습니다.

일기 미디어의 iCloud 동기화를 켜면 사진과 동영상은 개인 iCloud 공간에 저장됩니다. 앱을 삭제해도 동기화한 파일과 백업은 남을 수 있습니다.

사용자가 허용한 경우에만 HealthKit의 걸음 수, 수면, 칼로리 등을 읽어 요약을 표시합니다. 건강 데이터를 쓰거나 광고, 판매, 제3자 제공 목적으로 사용하지 않습니다.

사용자가 허용한 경우에만 iOS 캘린더 일정을 읽어 앱 안에 표시합니다. 외부 캘린더에는 일정을 쓰지 않습니다.

위치 정보는 날씨 표시와 사용자가 선택한 일기 위치 저장에 사용됩니다. Face ID 또는 Touch ID로 앱의 잠금을 해제하고 보호된 일기와 메모를 열 수 있습니다. lifelify는 생체 정보 자체에 접근하지 않습니다.

공유 편지 기능은 Firebase를 사용합니다. 편지 본문과 사진은 업로드 전에 종단 간 암호화되며, 개인 키는 사용자 기기에만 저장됩니다. 개발자와 Firebase는 편지 내용을 읽을 수 없습니다. 알림을 위해 표시 이름, 이모지, 친구 관계, FCM 토큰, 선호 언어 코드가 저장될 수 있습니다.

현재 버전에서는 AI 일기 채점, 선택한 기간의 AI 분석, AI 분석용 데이터 내보내기를 제공하지 않습니다. 일반적인 일기 작성과 저장된 데이터는 계속 사용할 수 있습니다. 이미 출시된 이전 버전에는 AI 분석 기능이 남아 있을 수 있습니다.

권한 변경은 iOS 설정 앱에서 할 수 있습니다. 문의: inazumimakoto@gmail.com

### 앱 내 구입 및 구독

앱 내 구입은 App Store에서 Apple 계정으로 관리합니다. 월간 및 연간 구독은 취소할 때까지 자동으로 갱신됩니다. 구독을 관리하거나 취소하려면 iPhone 설정에서 자신의 이름을 탭한 후 ‘구독’을 선택하세요. 평생 이용권은 한 번만 결제합니다. [이용 약관(Apple 표준 사용권 계약)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## 简体中文

lifelify 是一款个人生活记录应用，可管理日记、日程、待办、习惯、健康摘要、纪念日、Widget、锁屏日历和信件。

大多数数据仅保存在你的设备上。日记正文、任务、日程、习惯、备忘录、纪念日、日记地点、分类和标签不会被应用翻译或覆盖。

如果开启日记媒体的 iCloud 同步，照片和视频将保存到你的私人 iCloud 空间。删除 App 后，已同步的文件及备份可能会保留。

在你授权后，lifelify 会读取 HealthKit 中的步数、睡眠、卡路里等数据用于摘要展示。应用不会写入健康数据，也不会将健康数据用于广告、出售或提供给第三方。

在你授权后，lifelify 会读取 iOS 日历事件并显示在应用中。应用不会写入外部日历。

位置信息用于显示天气，以及在你选择时保存到日记地点。你可以通过面容 ID 或触控 ID 解锁应用并打开受保护的日记和备忘录。生物识别数据由 Apple 处理，lifelify 无法访问。

共享信件功能使用 Firebase。信件正文和照片会在上传前进行端到端加密，私钥仅保存在用户设备上，因此开发者和 Firebase 都无法读取信件内容。为了通知和配对，Firebase 可能保存显示名、表情、好友关系、FCM token 和首选语言代码。

当前版本不提供 AI 日记评分、指定时间段的 AI 分析以及 AI 分析用数据导出。你仍可记录日记并使用已保存的数据。已发布的旧版本可能仍包含 AI 分析功能。

你可以在 iOS 设置中管理健康、日历、位置、通知和 Face ID 权限。联系邮箱：inazumimakoto@gmail.com

### App 内购买和订阅

App Store 通过你的 Apple 账户管理购买项目。月度和年度订阅会自动续订，直到你取消。要管理或取消订阅，请打开 iPhone 的“设置”，轻点你的姓名，然后轻点“订阅”。终身使用权仅需购买一次。 [使用条款（Apple 标准许可协议）](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## 繁體中文

lifelify 是一款個人生活紀錄 App，可管理日記、行程、待辦、習慣、健康摘要、紀念日、Widget、鎖定畫面日曆與信件。

大多數資料只會儲存在你的裝置上。日記正文、任務、行程、習慣、備忘錄、紀念日、日記地點、分類與標籤不會被 App 翻譯或覆寫。

若開啟日記媒體的 iCloud 同步，照片與影片會儲存在你的私人 iCloud 空間。刪除 App 後，已同步的檔案與備份仍可能保留。

在你授權後，lifelify 會讀取 HealthKit 中的步數、睡眠、卡路里等資料用於摘要顯示。App 不會寫入健康資料，也不會將健康資料用於廣告、出售或提供給第三方。

在你授權後，lifelify 會讀取 iOS 行事曆事件並顯示在 App 中。App 不會寫入外部行事曆。

位置資訊用於顯示天氣，以及在你選擇時儲存到日記地點。你可以透過 Face ID 或 Touch ID 解鎖 App 並開啟受保護的日記和備忘錄。生物辨識資料由 Apple 處理，lifelify 無法存取。

共享信件功能使用 Firebase。信件正文與照片會在上傳前進行端對端加密，私鑰只保存在使用者裝置上，因此開發者與 Firebase 都無法讀取信件內容。為了通知與配對，Firebase 可能保存顯示名稱、表情符號、好友關係、FCM token 與偏好語言代碼。

目前版本不提供 AI 日記評分、指定期間的 AI 分析，以及 AI 分析用資料匯出。你仍可記錄日記並使用已儲存的資料。已發布的舊版本可能仍包含 AI 分析功能。

你可以在 iOS 設定中管理健康、行事曆、位置、通知與 Face ID 權限。聯絡信箱：inazumimakoto@gmail.com

### App 內購買與訂閱

App Store 會透過你的 Apple 帳號管理購買項目。月訂閱與年訂閱會自動續訂，直到你取消為止。若要管理或取消訂閱，請打開 iPhone 的「設定」，點一下你的姓名，再點「訂閱項目」。終身使用權只需購買一次。 [使用條款（Apple 標準授權協議）](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Deutsch

In lifelify kannst du Tagebuch führen und Termine, Aufgaben, Gewohnheiten und wichtige Tage verwalten. Diese Einträge werden auf deinem Gerät gespeichert. Deine eigenen Texte, Kategorien und Tags bleiben in der Sprache, in der du sie geschrieben hast. Wenn du die iCloud-Synchronisierung für Tagebuchmedien aktivierst, werden Fotos und Videos in deinem privaten iCloud-Speicher gesichert. Nach dem Löschen der App können synchronisierte Dateien und Gerätesicherungen erhalten bleiben.

Mit deiner Erlaubnis liest lifelify Schritte, Schlaf- und Aktivitätsdaten aus HealthKit sowie Termine aus deinen Kalendern. Beide Zugriffe dienen nur zum Lesen. Gesundheitsdaten werden weder verkauft noch für Werbung verwendet oder an Dritte weitergegeben. Dein Standort wird für das Wetter und auf Wunsch für Orte im Tagebuch verwendet. Mit Face ID oder Touch ID kannst du die App entsperren und geschützte Tagebucheinträge und Notizen öffnen. Deine biometrischen Daten verarbeitet Apple.

Für Briefe an andere nutzt lifelify Firebase. Text und Fotos werden vor dem Hochladen Ende-zu-Ende verschlüsselt. Die privaten Schlüssel bleiben auf den Geräten. Weder der Entwickler noch Firebase können die Briefe lesen. Für Zustellung und Benachrichtigungen speichert Firebase unter anderem Anzeigename, Emoji, Verknüpfungen mit Freunden, Push-Token und bevorzugte Sprache.

Diese Version enthält keine KI-Bewertung oder KI-Analyse von Tagebucheinträgen und keinen Export für solche Analysen. Gespeicherte Einträge bleiben verfügbar.

Berechtigungen für Gesundheit, Kalender, Standort, Mitteilungen und Face ID kannst du in den iOS-Einstellungen ändern. Bei Fragen zur App, zu deinem Konto oder zum Datenschutz erreichst du uns unter inazumimakoto@gmail.com.

### Käufe und Abonnements

Der App Store wickelt In-App-Käufe über deinen Apple Account ab. Monats- und Jahresabos verlängern sich automatisch, bis du sie kündigst. Öffne auf deinem iPhone die Einstellungen, tippe auf deinen Namen und dann auf „Abonnements“, um dein Abo zu verwalten oder zu kündigen. Der dauerhafte Zugang ist ein Einmalkauf. [Nutzungsbedingungen (Apple-Standardlizenz)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Français

lifelify réunit votre journal, votre agenda, vos tâches, vos habitudes et vos dates importantes. Ces données sont conservées sur votre appareil. Vos textes, catégories et étiquettes restent dans leur langue d’origine. Si vous activez la synchronisation des médias du journal, vos photos et vidéos sont enregistrées dans votre espace iCloud privé. Les médias synchronisés et les sauvegardes peuvent subsister après la suppression de l’app.

Avec votre accord, lifelify lit vos pas, votre sommeil et votre activité dans HealthKit ainsi que les événements de vos calendriers. L’app ne modifie aucune de ces données. Vos données de santé ne sont ni vendues, ni utilisées à des fins publicitaires, ni transmises à des tiers. Votre position sert à afficher la météo et, si vous le souhaitez, à associer un lieu à une entrée. Face ID ou Touch ID vous permet de déverrouiller l’app et d’ouvrir vos entrées de journal et vos notes protégées. Apple traite les données biométriques.

Les lettres partagées utilisent Firebase. Leur texte et les photos jointes sont chiffrés de bout en bout avant l’envoi. Les clés privées restent sur les appareils. Ni le développeur ni Firebase ne peuvent lire les lettres. Pour la remise et les notifications, Firebase conserve notamment le nom affiché, l’emoji, les liens entre amis, le jeton de notification et la langue choisie.

Cette version ne propose ni notation du journal par IA, ni analyse par IA, ni export destiné à cette analyse. Les entrées déjà enregistrées restent disponibles.

Les autorisations de santé, de calendrier, de position, de notifications et de Face ID se gèrent dans les réglages iOS. Pour toute question sur l’app, votre compte ou vos données, écrivez à inazumimakoto@gmail.com.

### Achats intégrés et abonnements

L’App Store gère les achats via votre compte Apple. Les abonnements mensuels et annuels se renouvellent automatiquement jusqu’à leur résiliation. Pour gérer ou résilier un abonnement, ouvrez Réglages sur votre iPhone, touchez votre nom, puis Abonnements. L’accès à vie est un achat unique. [Conditions d’utilisation (contrat de licence standard d’Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Español

Con lifelify puedes llevar un diario y organizar eventos, tareas, hábitos y fechas especiales. Estos registros se guardan en tu dispositivo. Tus textos, categorías y etiquetas se conservan en su idioma original. Si activas la sincronización del contenido multimedia del diario, las fotos y los vídeos se guardan en tu espacio privado de iCloud. Los archivos sincronizados y las copias de seguridad pueden conservarse después de eliminar la app.

Con tu permiso, lifelify lee los pasos, el sueño y la actividad de HealthKit y los eventos de tus calendarios. Ambos accesos son de solo lectura. Los datos de salud no se venden, no se usan con fines publicitarios ni se envían a terceros. Tu ubicación sirve para mostrar el tiempo y, si lo decides, guardar lugares en el diario. Puedes usar Face ID o Touch ID para desbloquear la app y abrir tus entradas de diario y notas protegidas. Apple gestiona los datos biométricos.

Las cartas compartidas se entregan mediante Firebase. El texto y las fotos se cifran de extremo a extremo antes de subirse y las claves privadas permanecen en los dispositivos. Ni el desarrollador ni Firebase pueden leer las cartas. Para gestionar la entrega y los avisos, Firebase guarda datos como el nombre visible, el emoji, los vínculos de amistad, el identificador de notificaciones y el idioma preferido.

Esta versión no incluye puntuaciones del diario con IA, análisis con IA ni exportación para esos análisis. Tus entradas guardadas siguen disponibles.

Puedes cambiar los permisos de salud, calendarios, ubicación, notificaciones y Face ID en los ajustes de iOS. Para consultas sobre la app, tu cuenta o tu privacidad, escribe a inazumimakoto@gmail.com.

### Compras y suscripciones

El App Store gestiona las compras a través de tu cuenta de Apple. Las suscripciones mensuales y anuales se renuevan automáticamente hasta que las cancelas. Para gestionar o cancelar una suscripción, abre Ajustes en el iPhone, toca tu nombre y después Suscripciones. El acceso de por vida se paga una sola vez. [Condiciones de uso (licencia estándar de Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Português (Brasil)

Com o lifelify, você pode manter um diário e organizar eventos, tarefas, hábitos e datas especiais. Esses registros ficam no dispositivo. Seus textos, categorias e etiquetas permanecem no idioma em que foram escritos. Se você ativar a sincronização de mídia do diário, suas fotos e seus vídeos serão salvos no seu espaço privado do iCloud. Arquivos sincronizados e backups podem permanecer depois que você apagar o app.

Com sua permissão, o lifelify lê passos, sono e atividade pelo HealthKit, além dos eventos dos seus calendários. Ambos os acessos são somente para leitura. Os dados de saúde não são vendidos, usados para publicidade nem enviados a terceiros. Sua localização é usada para mostrar o tempo e, se você quiser, salvar um lugar no diário. Você pode usar o Face ID ou o Touch ID para desbloquear o app e abrir suas anotações e entradas de diário protegidas. A Apple processa os dados biométricos.

O envio de cartas usa o Firebase. O texto e as fotos recebem criptografia de ponta a ponta antes do envio e as chaves privadas ficam nos dispositivos. Nem o desenvolvedor nem o Firebase conseguem ler as cartas. Para a entrega e as notificações, o Firebase armazena dados como nome de exibição, emoji, conexões entre amigos, token de notificação e idioma preferido.

Esta versão não inclui pontuação ou análise do diário por IA, nem exportação para esse fim. Seus registros salvos continuam disponíveis.

Você pode alterar as permissões de saúde, calendário, localização, notificações e Face ID nos ajustes do iOS. Para dúvidas sobre o app, sua conta ou privacidade, escreva para inazumimakoto@gmail.com.

### Compras e assinaturas

A App Store gerencia as compras pela sua Conta Apple. As assinaturas mensais e anuais são renovadas automaticamente até o cancelamento. Para gerenciar ou cancelar, abra Ajustes no iPhone, toque no seu nome e depois em Assinaturas. O acesso vitalício é uma compra única. [Termos de uso (licença padrão da Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## ไทย

คุณใช้ lifelify เพื่อเขียนไดอารี จัดตารางนัดหมาย จัดการงาน ติดตามนิสัย และบันทึกวันสำคัญได้ ข้อมูลเหล่านี้เก็บไว้ในอุปกรณ์ ข้อความ หมวดหมู่ และแท็กที่คุณสร้างจะคงภาษาเดิมไว้ หากเปิดการซิงค์สื่อในไดอารี รูปภาพและวิดีโอจะบันทึกในพื้นที่ iCloud ส่วนตัวของคุณ ไฟล์ที่ซิงค์และข้อมูลสำรองอาจยังอยู่หลังลบแอป

เมื่อคุณอนุญาต lifelify จะอ่านจำนวนก้าว ข้อมูลการนอนและกิจกรรมจาก HealthKit รวมถึงกิจกรรมจากปฏิทินของคุณ แอปอ่านข้อมูลเหล่านี้ได้อย่างเดียว ข้อมูลสุขภาพจะไม่ถูกขาย ใช้เพื่อโฆษณา หรือส่งต่อให้บุคคลที่สาม แอปใช้ตำแหน่งเพื่อแสดงสภาพอากาศและบันทึกสถานที่ในไดอารีเมื่อคุณเลือก คุณใช้ Face ID หรือ Touch ID เพื่อปลดล็อกแอปและเปิดดูไดอารีและโน้ตที่มีการป้องกันได้ โดย Apple เป็นผู้ประมวลผลข้อมูลชีวมิติ

จดหมายที่ส่งให้ผู้อื่นใช้บริการ Firebase ข้อความและรูปภาพจะเข้ารหัสตั้งแต่ต้นทางถึงปลายทางก่อนอัปโหลด โดยกุญแจส่วนตัวอยู่ในอุปกรณ์ ผู้พัฒนาและ Firebase จึงอ่านเนื้อหาจดหมายไม่ได้ สำหรับการส่งจดหมายและการแจ้งเตือน Firebase จะเก็บข้อมูล เช่น ชื่อที่แสดง อีโมจิ การจับคู่เพื่อน โทเค็นการแจ้งเตือน และภาษาที่เลือก

เวอร์ชันนี้ไม่มีการให้คะแนนหรือวิเคราะห์ไดอารีด้วย AI และไม่มีการส่งออกข้อมูลเพื่อการวิเคราะห์ดังกล่าว คุณยังใช้บันทึกที่บันทึกไว้ได้ตามเดิม

คุณเปลี่ยนสิทธิ์การเข้าถึงข้อมูลสุขภาพ ปฏิทิน ตำแหน่ง การแจ้งเตือน และ Face ID ได้ในการตั้งค่า iOS หากมีคำถามเกี่ยวกับแอป บัญชี หรือความเป็นส่วนตัว โปรดติดต่อ inazumimakoto@gmail.com.

### การซื้อภายในแอปและการสมัครสมาชิก

App Store จัดการการซื้อผ่านบัญชี Apple ของคุณ สมาชิกรายเดือนและรายปีจะต่ออายุโดยอัตโนมัติจนกว่าจะยกเลิก หากต้องการจัดการหรือยกเลิก ให้เปิดการตั้งค่าบน iPhone แตะชื่อของคุณ แล้วเลือกการสมัครรับ ส่วนสิทธิ์ตลอดชีพเป็นการซื้อครั้งเดียว [ข้อกำหนดการใช้งาน (ข้อตกลงสิทธิ์ใช้งานมาตรฐานของ Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Italiano

Con lifelify puoi tenere un diario e organizzare eventi, attività, abitudini e ricorrenze. Questi dati sono conservati sul dispositivo. Testi, categorie e tag rimangono nella lingua in cui li hai scritti. Se attivi la sincronizzazione dei contenuti multimediali del diario, foto e video vengono salvati nel tuo spazio iCloud privato. I file sincronizzati e i backup possono rimanere disponibili dopo l’eliminazione dell’app.

Con il tuo consenso, lifelify legge passi, sonno e attività da HealthKit e gli eventi dai tuoi calendari. Entrambi gli accessi sono in sola lettura. I dati sanitari non vengono venduti, usati per la pubblicità o trasmessi a terzi. La posizione serve per le previsioni meteo e, se lo desideri, per aggiungere un luogo al diario. Puoi usare Face ID o Touch ID per sbloccare l’app e aprire le voci del diario e le note protette. I dati biometrici sono gestiti da Apple.

Le lettere condivise utilizzano Firebase. Testo e foto sono protetti con crittografia end-to-end prima del caricamento. Le chiavi private restano sui dispositivi, quindi né lo sviluppatore né Firebase possono leggere le lettere. Per la consegna e le notifiche, Firebase conserva dati come nome visualizzato, emoji, collegamenti tra amici, token di notifica e lingua preferita.

Questa versione non offre valutazioni o analisi del diario con l’IA, né l’esportazione dei dati a tale scopo. Le voci già salvate rimangono disponibili.

Puoi modificare i permessi per salute, calendari, posizione, notifiche e Face ID nelle impostazioni di iOS. Per domande sull’app, sul tuo account o sulla privacy, scrivi a inazumimakoto@gmail.com.

### Acquisti in-app e abbonamenti

L’App Store gestisce gli acquisti tramite il tuo Apple Account. Gli abbonamenti mensili e annuali si rinnovano automaticamente fino alla disdetta. Per gestire o annullare un abbonamento, apri Impostazioni su iPhone, tocca il tuo nome e poi Abbonamenti. L’accesso a vita prevede un solo pagamento. [Condizioni d’uso (licenza standard Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Tiếng Việt

Bạn có thể dùng lifelify để viết nhật ký, quản lý lịch hẹn, việc cần làm, thói quen và ngày kỷ niệm. Các bản ghi này được lưu trên thiết bị. Nội dung bạn viết, tên danh mục và thẻ được giữ nguyên ngôn ngữ gốc. Nếu bật đồng bộ ảnh và video nhật ký, các tệp này sẽ được lưu trong iCloud riêng của bạn. Các tệp đã đồng bộ và bản sao lưu có thể vẫn còn sau khi xóa ứng dụng.

Khi bạn cho phép, lifelify đọc số bước, dữ liệu giấc ngủ và hoạt động từ HealthKit cùng các sự kiện trong lịch. Ứng dụng chỉ đọc những dữ liệu này. Dữ liệu sức khỏe không được bán, dùng cho quảng cáo hoặc gửi cho bên thứ ba. Vị trí dùng để hiển thị thời tiết và lưu địa điểm vào nhật ký khi bạn chọn. Bạn có thể dùng Face ID hoặc Touch ID để mở khóa ứng dụng và mở các mục nhật ký và ghi chú được bảo vệ. Apple xử lý dữ liệu sinh trắc học.

Tính năng gửi thư dùng Firebase. Nội dung thư và ảnh đính kèm được mã hóa đầu cuối trước khi tải lên. Khóa riêng nằm trên thiết bị nên cả nhà phát triển lẫn Firebase đều không thể đọc thư. Để gửi thư và thông báo, Firebase lưu thông tin như tên hiển thị, biểu tượng cảm xúc, liên kết bạn bè, mã thông báo đẩy và ngôn ngữ ưu tiên.

Phiên bản này không chấm điểm, phân tích nhật ký bằng AI hoặc xuất dữ liệu để phân tích bằng AI. Bạn vẫn có thể dùng các bản ghi đã lưu.

Bạn có thể thay đổi quyền truy cập sức khỏe, lịch, vị trí, thông báo và Face ID trong phần Cài đặt của iOS. Nếu có câu hỏi về ứng dụng, tài khoản hoặc quyền riêng tư, vui lòng gửi email đến inazumimakoto@gmail.com.

### Mua trong ứng dụng và gói đăng ký

App Store quản lý giao dịch mua qua Tài khoản Apple của bạn. Gói tháng và gói năm tự động gia hạn cho đến khi bạn hủy. Để quản lý hoặc hủy gói, hãy mở Cài đặt trên iPhone, chạm vào tên của bạn rồi chọn Đăng ký. Gói trọn đời chỉ cần thanh toán một lần. [Điều khoản sử dụng (thỏa thuận cấp phép tiêu chuẩn của Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Bahasa Indonesia

Gunakan lifelify untuk menulis jurnal serta mencatat acara, tugas, kebiasaan, dan hari penting. Catatan ini disimpan di perangkat. Teks, kategori, dan label yang Anda buat tetap dalam bahasa aslinya. Jika sinkronisasi media jurnal diaktifkan, foto dan video akan disimpan di ruang iCloud pribadi Anda. Berkas yang sudah disinkronkan dan cadangan dapat tetap tersimpan setelah aplikasi dihapus.

Dengan izin Anda, lifelify membaca data langkah, tidur, dan aktivitas dari HealthKit serta acara dari kalender Anda. Kedua akses tersebut hanya untuk membaca. Data kesehatan tidak dijual, digunakan untuk iklan, atau dikirim ke pihak ketiga. Lokasi dipakai untuk menampilkan cuaca serta menyimpan tempat di jurnal jika Anda memilihnya. Anda dapat menggunakan Face ID atau Touch ID untuk membuka kunci aplikasi serta mengakses entri jurnal dan memo yang dilindungi. Data biometrik diproses oleh Apple.

Pengiriman surat menggunakan Firebase. Isi surat dan lampiran foto dilindungi dengan enkripsi menyeluruh sebelum diunggah. Kunci privat tetap berada di perangkat, sehingga pengembang maupun Firebase tidak dapat membaca isi surat. Untuk pengiriman dan pemberitahuan, Firebase menyimpan data seperti nama tampilan, emoji, hubungan pertemanan, token pemberitahuan, dan pilihan bahasa.

Versi ini tidak menyertakan penilaian jurnal dengan AI, analisis AI, atau ekspor untuk analisis tersebut. Catatan yang sudah disimpan tetap tersedia.

Anda dapat mengubah izin Kesehatan, Kalender, Lokasi, Pemberitahuan, dan Face ID di Pengaturan iOS. Untuk pertanyaan tentang aplikasi, akun, atau privasi, kirim email ke inazumimakoto@gmail.com.

### Pembelian dalam aplikasi dan langganan

App Store mengelola pembelian melalui Akun Apple Anda. Langganan bulanan dan tahunan diperpanjang secara otomatis hingga dibatalkan. Untuk mengelola atau membatalkan langganan, buka Pengaturan di iPhone, ketuk nama Anda, lalu pilih Langganan. Akses seumur hidup hanya memerlukan satu kali pembayaran. [Ketentuan penggunaan (perjanjian lisensi standar Apple)](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)
