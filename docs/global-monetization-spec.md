# Global Monetization Spec

Updated December 1, 2026

## 1. Goal
- Keep Japan free.
- Offer paid plans outside Japan.
- Use a low-friction freemium model to reduce early churn.

## 2. Scope
- iOS app: `lifelog`
- In-app gating only. No ad SDK integration.
- Existing JP users remain fully free.

## 3. Monetization Model
- Japan storefront (`JP` or `JPN`): all features are free.
- Other storefronts: free tier with monthly and yearly auto-renewable subscriptions or a one-time Lifetime purchase.

## 4. Free vs Premium (Non-Japan)
- Free:
  - Habit registration: up to 3 active habits.
  - Countdown registration: up to 1 item.
  - Unlimited diary photo attachments, viewing and playback of saved videos, and iCloud diary photo and video storage.
  - System app appearance and the default app icon.
  - Calendar display settings, app lock, biometric authentication, diary and memo text hiding, and authentication when opening a diary or memo.
  - Schedule calendar and recurring schedules, diary, tasks, shopping list, health history, and store recovery.
- Premium:
  - Habit grass/heatmap displays.
  - Review calendar map view.
  - Letter to the Future.
  - Letter to Loved One (shared letters).
  - Lock Screen calendar wallpaper generation.
  - Home Screen and Lock Screen widgets.
  - Diary location save.
  - Unlimited habits/countdowns.
  - App theme presets, custom background and accent colors, and a Home Screen icon that follows the chosen theme.
  - New diary video attachments from both the diary and location media pickers.

## 5. UX Policy
- Do not hard-block all app usage for non-paying users.
- Offer the paywall at gated actions and in the lifelify Premium settings section on non-Japan storefronts.
- When a free user selects photos and videos together, import the photos and offer the Premium plan for adding videos.
- Show the localized product name, description, period and price before purchase. Include renewal, cancellation and one-time purchase terms, the Apple Standard EULA, the privacy policy, and purchase restoration. Provide access to Apple's subscription management sheet for Premium users outside Japan.
- Keep core daily utility flows (calendar/task/diary) always usable.
- Do not add ads.

## 6. Technical Design
- `MonetizationService` uses StoreKit 2's `Storefront.current` and `Storefront.updates`. It starts with the StoreKit 1 storefront when available and the device locale region as a fallback. The policy trims and compares country codes case-insensitively and accepts both `JP` and `JPN`.
- The service resolves verified entitlements, refreshes product prices when the storefront changes, and updates shared Premium access in the App Group when the effective access changes.
- Apply feature gates at entry points:
  - Habits/Countdown add actions
  - Review map tab
  - Letter feature screens
  - Habit heatmap sections
  - Lock Screen calendar settings and App Intent generation
  - Widget content surfaces
  - App theme appearance and theme-linked icon settings
  - New video imports from either diary media picker

## 7. App Store Connect Setup
- Create products:
  - `com.inazumimakoto.lifelify.premium.monthly`
  - `com.inazumimakoto.lifelify.premium.yearly`
  - `com.inazumimakoto.lifelify.premium.lifetime`
- Set availability:
  - Non-JP regions: products available
  - JP: products unavailable (Japan remains free)
- Keep app availability global (or staged rollout by country as needed).
- Use the `asc` CLI workflow in the [rollout checklist](app-store-connect-rollout-checklist.md) to review metadata, product availability, and localization.
- Cover app UI, widgets, App Intents, notifications, App Store metadata, and IAP descriptions in all 13 languages: `ja`, `en`, `ko`, `zh-Hans`, `zh-Hant`, `de`, `fr`, `es`, `pt-BR`, `th`, `it`, `vi`, and `id`. Letter notification language codes fall back to English and normalize all Portuguese variants to `pt-BR`.

## 8. Data/Behavior Rules
- If user exceeds free cap after losing premium:
  - Items above free cap are hidden in free tier.
  - Hidden items are restored automatically when premium is active again.
- When Premium expires, the app follows system appearance and uses its default icon. The saved theme and icon preference remain available and are applied again when Premium returns.
- Saved videos stay accessible and continue to sync to iCloud after Premium expires.

## 9. Non-Goals (Current Phase)
- No web paywall.
- No ads or ad-removal SKU.

## 10. Product Lineup
- Monthly subscription: `US$1.99`
- Yearly subscription: `US$14.99`
- Lifetime unlock: `US$29.99`
- Pricing is USD-based and Apple-adjusted for other available storefronts.
