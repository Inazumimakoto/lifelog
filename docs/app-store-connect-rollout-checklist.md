# App Store Connect 海外公開チェックリスト

更新日 2026-12-04

アプリ本体の対応言語は `ja`、`en`、`ko`、`zh-Hans`、`zh-Hant`、`de`、`fr`、`es`、`pt-BR`、`th`、`it`、`vi`、`id` の13言語。App Store Connect のメタデータは14ロケール。米国ストアでも利用されるスペイン語（メキシコ）の `es-MX` を追加し、アプリ本体は `es-ES` と同じ `es` を使う。

## 1. リリース前提

- アプリ内の独自言語切替 UI は作らず、iOS のアプリ言語設定に従う。
- 既存ユーザーの本文、カテゴリ名、タグ名、場所名、手紙本文は翻訳・上書きしない。
- 日本の App Store ストアフロントでは全機能を無料で使える。StoreKit の `JPN` とロケールや Debug 用の `JP` はともに日本として判定する。
- IAP は日本を除く対象地域で販売する。
- 日本以外ではアプリテーマ・テーマ連動アイコンの変更と日記への新規動画添付が Premium。無料でも日記の写真添付は無制限で、既存動画の再生と iCloud 写真・動画同期を利用できる。
- カレンダー表示設定、アプリロック、生体認証、日記・メモの本文非表示と閲覧時認証、買い物リスト、繰り返し予定、健康履歴、ストレージの復旧は無料。

## 2. App Store Connect 設定

- Paid Apps Agreement、税務、銀行情報が有効か確認する。
- 上記14ロケールのアプリ情報とバージョンのローカライズを作成する。App Store Connect で使う `en-US`、`de-DE`、`fr-FR`、`es-ES` などのコードは Apple の [ロケールコード一覧](https://developer.apple.com/documentation/appstoreconnectapi/managing-metadata-in-your-app-by-using-locale-shortcodes) を確認する。
- `docs/app-store-localization.md` の App metadata を各ロケールに転記する。米国向けの `es-MX` にはメキシコ向けのスペイン語原稿と、現地語・英語を組み合わせた専用 Keywords を使う。英語の語は `en-US` と重複しないことを確認する。
- アプリの13言語のスクリーンショットを用意し、追加の `es-MX` 商品ページにもスペイン語画像が表示されることを確認する。スクショ文言はアプリ言語に合わせ、ユーザー保存データ由来の日本語を混ぜない。
- Support URL / Privacy URL は `docs/lifelog-support.md` の公開先にする。
- Privacy Nutrition Label を更新する:
  - HealthKit: 読み取りのみ、第三者提供なし。
  - Calendar: 読み取りのみ。
  - Location: 天気表示と日記保存。
  - Firebase: 共有手紙、認証、通知、暗号化済み添付。
- AI分析機能の撤去を反映した Support / Privacy 文書を公開し、旧版の説明や審査メモを更新する。サーバー停止など未実施の運用作業は `docs/ai-analysis-retirement.md` を参照。

## 3. IAP 設定

- サブスクリプショングループ: `Lifelify Premium`
- 商品:
  - `com.inazumimakoto.lifelify.premium.monthly`
  - `com.inazumimakoto.lifelify.premium.yearly`
  - `com.inazumimakoto.lifelify.premium.lifetime`
- サブスクリプショングループの表示名と、3商品の表示名・説明を `docs/app-store-localization.md` から `es-MX` を含む14ロケール分入力する。
- Availability:
  - Japan: すべて販売不可。
  - Japan 以外: 販売可。
- 初期価格:
  - Monthly: `US$1.99`
  - Yearly: `US$14.99`
  - Lifetime: `US$29.99`
- アプリ本体の審査提出時に IAP も一緒に提出する。

### `asc` CLI

1. `asc auth status --validate` で認証を確認する。`asc apps list --bundle-id com.inazumimakoto.lifelog` で対象を確認する。
2. `asc metadata pull --app "$APP_ID" --version "$APP_VERSION" --dir "$METADATA_DIR"` で現行値を取得する。14ロケールの変更を反映し、`asc metadata validate --dir "$METADATA_DIR" --version "$APP_VERSION"` でローカル検証する。同じ取得対象で `asc metadata plan` を実行する。計画全体が意図どおりなら `asc metadata approve --all` で承認し、`asc metadata apply --app "$APP_ID" --version "$APP_VERSION" --dir "$METADATA_DIR" --review-dir .asc/metadata/review --confirm` で適用する。
3. `asc subscriptions groups list --app "$APP_ID"`、`asc subscriptions list --group-id "$GROUP_ID"`、`asc iap list --app "$APP_ID"` で既存の商品を照合する。サブスクリプションと買い切りの価格・販売地域は `asc subscriptions pricing plan-availability show`、`asc iap pricing availability view` および各 `pricing summary` で確認する。
4. `asc subscriptions groups versions localizations`、`asc subscriptions versions localizations`、`asc iap versions localizations` で該当するバージョンの翻訳を管理する。インポート時は `--dry-run` で差分を確認し、適用後は `list` で結果を確認する。

### Keywords がバイト数で拒否された場合

- 原稿はカンマを含めて100文字以内。日本語の公開版では99文字・257 UTF-8バイトで、末尾の「バレットジャーナル」まで検索で確認済み。手元の `asc 7.4.0` のオフライン検証はこの原稿を受理し、101文字の場合はエラーを返した。Apple の資料には文字数とバイト数の両方の記載がある。[商品ページのガイド](https://developer.apple.com/app-store/product-page/)・[フィールド仕様](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)
- CLI でバイト数エラーが出たロケールは、App Store Connect の Web 画面で全文を保存し、開き直して末尾まで照合する。Web でも拒否された場合は、先頭の優先語を残し、末尾からカンマと語を一組ずつ除いて100 UTF-8バイト以内にする。保存できた値を記録し、次回の計画はその値を基準に確認する。

## 4. Build / Test

- Release build:
  - `xcodebuild -project lifelog.xcodeproj -scheme lifelog -configuration Release -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO`
- Unit/UI tests:
  - `xcodebuild test -project lifelog.xcodeproj -scheme lifelog -destination 'platform=iOS Simulator,name=iPhone 17 Pro'`
  - 指定 Simulator がない場合は、利用可能な iPhone Simulator に置き換える。
  - Keychain / E2EE テストのため、test では `CODE_SIGNING_ALLOWED=NO` を付けない。
- Firebase Functions:
  - `cd functions && npm run build`
- ローカライズ検査:
  - `xcodebuild -exportLocalizations -project lifelog.xcodeproj -localizationPath /tmp/lifelog-loc-export -exportLanguage ja`
  - `rg "ja_JP|ja-JP" lifelog LifelogWidgets functions docs README.md`
  - `.xcstrings` の13言語の欠落と `%@` / `%lld` などのプレースホルダ差分を検査する。

### Xcode の StoreKit Testing

1. リポジトリ直下の `Lifelify.storekit` を Xcode プロジェクトにファイル参照として追加する。ファイルのコピーと Target Membership はオフにする。
2. `Product → Scheme → Edit Scheme → Run → Options → StoreKit Configuration` で `Lifelify.storekit` を選択する。初期ストアフロントは `USA`。
3. Simulator で3商品の表示と購入、復元、サブスクリプション失効後の状態を確認する。Xcode の `Debug → StoreKit → Manage Transactions` でテスト取引を管理する。
4. App Store Connect の Sandbox 商品で検証するときは、スキームの `StoreKit Configuration` を `None` に戻す。

[Apple の StoreKit Testing 設定手順](https://developer.apple.com/documentation/xcode/setting-up-storekit-testing-in-xcode)

## 5. Simulator QA

各言語で `-AppleLanguages` / `-AppleLocale` または iOS の App Language を使って確認する。

- `ja`: 日本語、日本 storefront 無料解放。
- `en`: English、US storefront、premium lock / paywall / restore。
- `ko`: 한국어、KR storefront、主要タブと通知文言。
- `zh-Hans`: 简体中文、CN/US storefront、Widget と壁紙カレンダー導線。
- `zh-Hant`: 繁體中文、TW storefront 想定、手紙導線と App Intent。
- `de`、`fr`、`es`、`pt-BR`、`th`、`it`、`vi`、`id` は主要タブ、購入画面、通知、ウィジェットの表示を確認する。

確認画面:

- Today
- Calendar / event editor / category settings
- Tasks
- Diary editor / emotion tags / location tags
- Habits / countdown / premium lock
- Journal / review map
- Settings / permission setup / premium paywall
- Letter to Future
- Shared Letters
- Widgets: schedule, habits, memo, anniversary
- App Intent: `UpdateWallpaperCalendarIntent`
- Local notifications and Firebase letter notifications

## 6. TestFlight / Sandbox QA

- Sandbox Tester を作成する。
- 日本ストアフロント（`JP` / `JPN`）:
  - 課金商品が販売不可でも全機能が利用できる。
  - 設定に Premium セクションが表示されない。購入画面を開いた場合は日本ストアの無料案内が表示される。
- 非JP storefront:
  - 無料上限が有効。
  - 月額 / 年額 / 買い切り購入が通る。
  - 復元後に entitlement が復旧する。
  - Widget / Letter / Review Map / Wallpaper Calendar の lock が解除される。
  - 無料状態でそれぞれのメディアピッカーから写真と動画を一緒に選ぶと、写真が追加され、動画添付の Premium 案内が出る。保存済み動画の再生・同期ができる。
  - Premium の失効時にシステムの外観と標準アイコンに戻り、再購入後に保存済みのテーマとアイコン設定が反映される。
  - 価格、利用期間、自動更新・解約条件、利用規約とプライバシーポリシーのリンク、購入復元、サブスクリプション管理を確認する。
- FCM:
  - `users.preferredLanguageCode` が保存される。
  - Functions が13言語の通知文言を出し分ける。

## 7. 提出直前

- App Store の14ロケールでメタデータとスクリーンショットの表示を確認した。
- サブスクリプショングループと IAP 商品が14ロケールでローカライズ済み。
- Support / Privacy URL が公開 URL でアクセスできる。
- Firebase Functions を本番へ deploy するタイミングを決める。
- Push notification capability、Associated Domains、App Groups、Keychain / Sign in with Apple entitlement を確認する。
- 審査メモに以下を明記する:
  - JP storefront は無料、非JP storefront は premium。
  - Shared letters are end-to-end encrypted.
  - This release removes AI diary scoring, AI period analysis, and data export for AI analysis.

## 8. リリース後モニタリング

- 1日目: crash、purchase failure、restore failure、FCM notification failure。
- 7日目: 米国ストアで `en-US`・`es-MX` 固有語による検索結果を確認し、日本では「日記 習慣」「習慣 草」の順位を更新前と比較する。
- 7日目: locale 別 retention、paywall conversion、review sentiment。
- 14日目: 月額 / 年額 / 買い切り比率、無料上限到達率。
- 30日目: 解約傾向、地域別CVR、スクショ/metadataの改善候補。

## 9. Apple 公式参考リンク

- App availability: https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/manage-availability-for-your-app-on-the-app-store
- IAP availability: https://developer.apple.com/help/app-store-connect/manage-in-app-purchases/set-availability-for-in-app-purchases/
- Subscription availability: https://developer.apple.com/help/app-store-connect/manage-subscriptions/set-availability-for-an-auto-renewable-subscription
- Subscription pricing: https://developer.apple.com/help/app-store-connect/manage-subscriptions/manage-pricing-for-auto-renewable-subscriptions
