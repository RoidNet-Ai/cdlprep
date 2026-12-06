import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../billing/billing.dart';
import '../config/app_config.dart';
import 'ad_config.dart';

/// Adaptive banner for the bottom of a screen. Collapses to nothing when ads
/// are disabled, unsupported (web) or while no ad has loaded, so the layout
/// never shows an empty box.
class BannerAdBar extends ConsumerStatefulWidget {
  const BannerAdBar({super.key});

  @override
  ConsumerState<BannerAdBar> createState() => _BannerAdBarState();
}

class _BannerAdBarState extends ConsumerState<BannerAdBar> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _requested = false;
  // Retry a failed banner: 30 s, 60 s, then every 5 min, five retries max.
  static const _backoff = [
    Duration(seconds: 30),
    Duration(seconds: 60),
    Duration(minutes: 5),
    Duration(minutes: 5),
    Duration(minutes: 5),
  ];
  int _attempts = 0;
  Timer? _retryTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested || !AppConfig.adsEnabled || kIsWeb) return;
    _requested = true;
    // Consent first: wait until the consent flow lets ads start.
    if (AdConfig.adsReady.value) {
      _load();
    } else {
      AdConfig.adsReady.addListener(_onReady);
    }
  }

  void _onReady() {
    if (AdConfig.adsReady.value) {
      AdConfig.adsReady.removeListener(_onReady);
      if (mounted) _load();
    }
  }

  Future<void> _load() async {
    // Never fetch an ad for a Pro user (Pro can start after adsReady fired).
    if (ref.read(billingProvider).pro) return;
    final width = MediaQuery.of(context).size.width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (size == null || !mounted) return;
    final ad = BannerAd(
      adUnitId: AdConfig.bannerUnitId,
      size: size,
      request: AdRequest(nonPersonalizedAds: AdConfig.nonPersonalized),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed (${error.code}): ${error.message}');
          ad.dispose();
          if (mounted) setState(() => _ad = null);
          if (mounted && _attempts < _backoff.length) {
            _retryTimer?.cancel();
            _retryTimer = Timer(_backoff[_attempts++], () {
              if (mounted) _load();
            });
          }
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    AdConfig.adsReady.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(billingProvider).pro) return const SizedBox.shrink();
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    // No SafeArea here: the shell NavigationBar already clears the system
    // inset; padding both leaves a dead band between banner and nav bar.
    return SizedBox(
      width: double.infinity,
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
