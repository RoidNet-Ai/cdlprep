import 'package:flutter/foundation.dart';

/// AdMob IDs. Real IDs are used in release builds only; debug and profile
/// builds always use Google's official test IDs so development never counts
/// as real impressions. Only the Banner format is used by the app today.
/// Interstitial, rewarded, native and app-open IDs were supplied by the owner
/// but are intentionally not wired, because no screen uses those formats.
class AdConfig {
  AdConfig._();

  // Google's public test banner unit IDs.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';

  // Owner-supplied production banner unit IDs.
  static const String _prodBannerAndroid =
      'ca-app-pub-1953373847953177/1207136733';
  static const String _prodBannerIos = 'ca-app-pub-1953373847953177/4703058806';

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId => kReleaseMode
      ? (_ios ? _prodBannerIos : _prodBannerAndroid)
      : (_ios ? _testBannerIos : _testBannerAndroid);
}
