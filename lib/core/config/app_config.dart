/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.cdlprep';
  static const String packageSuffix = 'cdlprep';
  static const String appName = 'CDL Prep';
  static const String storeTitle = 'CDL Prep: Practice Test 2027';
  static const String developerName = 'RoidNet';

  // Monetization: AdMob banner on Home and Practice. IAP stays off.
  /// Free tier: full mock exams per day. Applies only when billing is
  /// configured (RevenueCat keys passed at build time).
  static const int freeMocksPerDay = 1;
  static const bool adsEnabled = false; // re-enable when real AdMob unit IDs land (release currently falls back to Google test IDs; workflow secret missing) // banner only; IDs in core/ads/ad_config.dart
  static const bool iapEnabled = false;

  // Links (all external links carry UTM tracking).
  static const String website =
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String whatsapp =
      'https://wa.me/905417121571?utm_source=$packageSuffix';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Exam rules
  static const double passScore = 0.8; // 80% like the real CDL knowledge test
  static const int examTimePerQuestionSec = 72; // ~1.2 min/question, real pace

  // Daily goal options (questions/day)
  static const List<int> dailyGoalOptions = [10, 20, 30];
  static const int defaultDailyGoal = 20;
}
