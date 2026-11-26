/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.cdlprep';
  static const String packageSuffix = 'cdlprep';
  static const String appName = 'CDL Prep';
  static const String storeTitle = 'CDL Prep: Practice Test 2026';
  static const String developerName = 'RoidNet';

  // Monetization: intentionally off until the owner wires real keys.
  // Extension points: AdSlots (home/practice/results) and PaywallGate.
  static const bool adsEnabled = false;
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
