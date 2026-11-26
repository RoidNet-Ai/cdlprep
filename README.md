# CDL Prep (com.roidnet.cdlprep)

US Commercial Driver's License knowledge-test prep. Flutter, offline-first, English.

- Practice by category, timed exam simulator (80% pass like the real test),
  missed-question review queue, bookmarks, search, per-category stats.
- Question bank: original questions in `assets/questions/*.json`, each with an
  explanation and a public federal source (49 CFR / FMCSA guidance).
- CI: GitHub Actions. Debug-signed APK on every push; signed release via
  `android_release.yml` (keystore secrets + optional Telegram delivery, same
  flow as soft75). Screenshots via `screenshots.yml`.
- Monetization intentionally off (`AppConfig.adsEnabled` / `iapEnabled`);
  extension points reserved for a later paywall and ad slots.
