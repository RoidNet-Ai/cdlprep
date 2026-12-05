import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ads/ad_config.dart';
import 'core/billing/billing.dart';
import 'core/config/app_config.dart';
import 'core/reminders/reminders.dart';
import 'core/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // Re-apply the opt-in study reminder (follows time-zone changes). Best effort.
  try {
    await Reminders.refresh(prefs);
  } catch (_) {}

  // Pro users: skip the consent flow and the ads SDK entirely.
  if (AppConfig.adsEnabled && !kIsWeb && !BillingNotifier.cachedPro(prefs)) {
    // Ask for consent where required (EEA/UK), then start the ads SDK.
    // Never block app start on it.
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (await ConsentInformation.instance.canRequestAds()) {
          // iOS: ask for tracking permission before the ads SDK starts.
          // If it is not granted, only non-personalized ads are requested.
          if (defaultTargetPlatform == TargetPlatform.iOS) {
            try {
              var status =
                  await AppTrackingTransparency.trackingAuthorizationStatus;
              if (status == TrackingStatus.notDetermined) {
                status =
                    await AppTrackingTransparency.requestTrackingAuthorization();
              }
              AdConfig.nonPersonalized = status != TrackingStatus.authorized;
            } catch (_) {
              AdConfig.nonPersonalized = true;
            }
          }
          await MobileAds.instance.initialize();
          AdConfig.adsReady.value = true;
        }
      },
      (error) async {
        // A failed consent refresh must not silently kill ads: earlier
        // consent state may already allow requests.
        debugPrint('UMP update failed (${error.errorCode}): ${error.message}');
        try {
          if (await ConsentInformation.instance.canRequestAds()) {
            if (defaultTargetPlatform == TargetPlatform.iOS) {
              AdConfig.nonPersonalized = true;
            }
            await MobileAds.instance.initialize();
            AdConfig.adsReady.value = true;
          }
        } catch (e) {
          debugPrint('Ads fallback init failed: $e');
        }
      },
    );
  }

  runApp(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const CdlPrepApp(),
    ),
  );
}
