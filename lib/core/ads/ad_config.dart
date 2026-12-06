import 'package:flutter/foundation.dart';

/// AdMob IDs. The committed code carries only Google's public test IDs.
/// Real banner unit IDs are supplied at build time with
/// `--dart-define=ADMOB_BANNER_ANDROID=...` and `--dart-define=ADMOB_BANNER_IOS=...`.
/// Without them every build shows test ads. Only the Banner format is used.
class AdConfig {
  AdConfig._();

  // Google's public test banner unit IDs.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';

  static const String _definedBannerAndroid = String.fromEnvironment(
    'ADMOB_BANNER_ANDROID',
  );
  static const String _definedBannerIos = String.fromEnvironment(
    'ADMOB_BANNER_IOS',
  );

  // Owner's real AdMob banner unit IDs (release builds).
  static const String _realBannerAndroid =
      'ca-app-pub-1953373847953177/1207136733';
  static const String _realBannerIos = 'ca-app-pub-1953373847953177/4703058806';
  // Declared from his AdMob file (6 Dec 2026). These formats are not
  // served by this app today; the IDs are recorded so nothing is lost.
  static const String interstitialAndroid =
      'ca-app-pub-1953373847953177/5951876154';
  static const String interstitialIos =
      'ca-app-pub-1953373847953177/2446095976';
  static const String rewardedAndroid =
      'ca-app-pub-1953373847953177/7727992254';
  static const String rewardedIos = 'ca-app-pub-1953373847953177/6395414421';
  static const String nativeAndroid = 'ca-app-pub-1953373847953177/6414910583';
  static const String nativeIos = 'ca-app-pub-1953373847953177/8372642822';
  static const String appOpenAndroid = 'ca-app-pub-1953373847953177/9806139495';
  static const String appOpenIos = 'ca-app-pub-1953373847953177/7549183801';

  /// True on iOS when tracking permission was not granted: request
  /// non-personalized ads only.
  static bool nonPersonalized = false;

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId {
    if (_ios) {
      if (_definedBannerIos.isNotEmpty) return _definedBannerIos;
      return kReleaseMode ? _realBannerIos : _testBannerIos;
    }
    if (_definedBannerAndroid.isNotEmpty) return _definedBannerAndroid;
    return kReleaseMode ? _realBannerAndroid : _testBannerAndroid;
  }
}
