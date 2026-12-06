# CDL Prep (com.roidnet.cdlprep)

US Commercial Driver's License knowledge-test prep. Flutter, offline-first. UI in English, Spanish and Arabic.

- Practice by category, timed exam simulator (80% pass like the real test),
  missed-question review queue, bookmarks, search, per-category stats.
- Question bank: original questions in `assets/questions/*.json`, each with an
  explanation and a public federal source (49 CFR / FMCSA guidance).
- Arabic question text (`qAr` / `choicesAr`) is app-team written, translated
  from the verified English questions, and has NOT been native-reviewed.
  The loader falls back to English for any question without Arabic text.
  Explanations stay in the source language.
- CI: GitHub Actions. Debug-signed APK on every push; signed release via
  `android_release.yml` (keystore secrets + optional Telegram delivery). Screenshots via `screenshots.yml`.
- Monetization is on (`AppConfig.adsEnabled` / `iapEnabled`): AdMob banners
  on Home and Practice, and one 90-day pass sold through the paywall
  (RevenueCat) that removes all ads while it lasts.

## Post-launch

- QA1 F3 (decided 2026-12-06): add `AppUpdateService` + Firestore `config/app_control` once Firebase is in scope; deferred until after first publish so data-safety and privacy forms are settled first (reference: citizenshiptest).

## Monetization (RevenueCat, entitlement `pro`)

Products (store ids `com.roidnet.cdlprep.<id>`), chosen from what top CDL apps offer (weekly, monthly, yearly, lifetime):

| Product id | Type | Price (US) |
|---|---|---|
| pro_weekly | auto-renewing, weekly | $4.99 |
| pro_monthly | auto-renewing, monthly | $12.99 |
| pro_yearly | auto-renewing, yearly (default, 3-day trial) | $39.99 |
| pro_lifetime | one-time | $59.99 |
| pro_lifetime_welcome | one-time, welcome offering | $34.99 |

Offerings: `default` ($rc_weekly, $rc_monthly, $rc_annual, $rc_lifetime) and `welcome` (lifetime only, shown once when the first paywall is closed). Keys come from `RC_ANDROID_KEY` / `RC_IOS_KEY` via dart-define.

iOS metadata: `fastlane/metadata/ios/<locale>/` is the canonical iOS source; top-level `fastlane/metadata/<locale>/` dirs are synced copies of it.

Versioning: `pubspec.yaml` 1.0.0+1 is a placeholder; `android_release.yml` sets version name/code from its manual workflow inputs at build time (internal builds have used vc3-vc6).
