import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/app_state.dart';
import '../clock.dart';

/// RevenueCat public SDK keys are passed at build time, for example
/// `--dart-define=RC_ANDROID_KEY=goog_xxx --dart-define=RC_IOS_KEY=appl_xxx`.
/// Without a key for the current platform billing stays off: nothing is
/// gated and no paywall is shown, so a build without keys never locks users.
class BillingConfig {
  BillingConfig._();

  static const String androidKey = String.fromEnvironment('RC_ANDROID_KEY');
  static const String iosKey = String.fromEnvironment('RC_IOS_KEY');

  /// Entitlement identifier configured in RevenueCat.
  static const String entitlement = 'pro';

  /// Offering identifier of the one-time welcome offer (optional).
  static const String welcomeOffering = 'welcome';

  static String get apiKey {
    if (kIsWeb) return '';
    return defaultTargetPlatform == TargetPlatform.iOS ? iosKey : androidKey;
  }

  /// Store product ids follow com.roidnet.cdlprep.`<product>`. Matching is done
  /// with "contains" because Google appends the base plan to subscription ids.
  static const String weekly = 'pro_weekly';
  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String lifetime = 'pro_lifetime';

  /// The one product sold today: a non-renewing pass. Package lookup key in
  /// the default offering is `access_90day`; the store product id is
  /// com.roidnet.cdlprep.access_90day.
  static const String pass = 'access_90day';
  static const int passDays = 90;
}

/// Intended US launch prices (USD) per store product, decided from what the
/// top CDL prep apps charge. The stores own the real price: the paywall always
/// shows `storeProduct.priceString`. Keep in sync with README.md and the
/// RevenueCat/store catalog.
class ProductCatalog {
  ProductCatalog._();

  static const Map<String, double> usdPrices = {
    BillingConfig.weekly: 4.99,
    BillingConfig.monthly: 12.99,
    BillingConfig.yearly: 39.99,
    BillingConfig.lifetime: 59.99,
    'pro_lifetime_welcome': 34.99,
  };
}

class BillingState {
  const BillingState({
    this.configured = false,
    this.pro = false,
    this.current,
    this.welcome,
    this.loading = false,
    this.error,
    this.passEnds,
  });

  final bool configured;
  final bool pro;
  final Offering? current;
  final Offering? welcome;
  final bool loading;
  final String? error;

  /// When the active 90-day pass ends, if one is active.
  final DateTime? passEnds;

  /// True when free-tier limits and paywalls apply.
  bool get gating => configured && !pro;

  BillingState copyWith({
    bool? configured,
    bool? pro,
    Offering? current,
    Offering? welcome,
    bool? loading,
    String? error,
    DateTime? passEnds,
    bool clearError = false,
  }) => BillingState(
    configured: configured ?? this.configured,
    pro: pro ?? this.pro,
    current: current ?? this.current,
    welcome: welcome ?? this.welcome,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    passEnds: passEnds ?? this.passEnds,
  );
}

class BillingNotifier extends Notifier<BillingState> {
  static const _proKey = 'pro_cached';

  @override
  BillingState build() {
    final prefs = ref.watch(prefsProvider);
    Future.microtask(_init);
    final start = prefs.getInt(_passStartKey) ?? 0;
    final cached = prefs.getBool(_proKey) ?? false;
    // A cached pro flag that came from the pass lapses when the 90 days end.
    final pro = start > 0 && !_passActive(start) ? false : cached;
    return BillingState(
      pro: pro,
      passEnds: _passActive(start) ? _passEnd(start) : null,
    );
  }

  Future<void> _init() async {
    final key = BillingConfig.apiKey;
    if (key.isEmpty) return;
    try {
      await Purchases.configure(PurchasesConfiguration(key));
      state = state.copyWith(configured: true);
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
      await refreshOfferings();
    } catch (_) {
      state = state.copyWith(error: 'init');
    }
  }

  static const _passStartKey = 'pass_start_ms';

  /// Cached Pro state for code that runs before Riverpod is ready (the ads
  /// init in main, the banner widget). Mirrors the pass-lapse rule.
  static bool cachedPro(SharedPreferences prefs) {
    final start = prefs.getInt(_passStartKey) ?? 0;
    final cached = prefs.getBool(_proKey) ?? false;
    return start > 0 && !_passActive(start) ? false : cached;
  }

  /// The 90-day pass is a one-time product: neither store nor RevenueCat
  /// expires it, so access is enforced here as purchase date + 90 days.
  /// Older subscription/lifetime customers keep the "pro" entitlement.
  void _apply(CustomerInfo info) {
    final prefs = ref.read(prefsProvider);
    var start = prefs.getInt(_passStartKey) ?? 0;
    final fromStore = passStartFrom(
      info.nonSubscriptionTransactions.map(
        (t) => (t.productIdentifier, t.purchaseDate),
      ),
    );
    if (fromStore > start) start = fromStore;
    // Fallback: the entitlement itself came from the pass product but the
    // transaction list lacks it. Use the entitlement's purchase date so the
    // pass can never become lifetime.
    final ent = info.entitlements.active[BillingConfig.entitlement];
    if (start == 0 &&
        ent != null &&
        ent.productIdentifier.contains(BillingConfig.pass)) {
      start =
          DateTime.tryParse(ent.latestPurchaseDate)?.millisecondsSinceEpoch ??
          0;
    }
    if (start > 0) prefs.setInt(_passStartKey, start);
    final passActive = _passActive(start);
    final entitled = info.entitlements.active.containsKey(
      BillingConfig.entitlement,
    );
    // A pass-only customer's entitlement never lapses on its own, so it only
    // counts when there is no pass on record.
    final pro = start > 0 ? passActive || _hasOtherEntitlement(info) : entitled;
    prefs.setBool(_proKey, pro);
    state = state.copyWith(
      pro: pro,
      passEnds: passActive ? _passEnd(start) : null,
    );
  }

  /// Latest purchase date (ms) of the pass among store transactions.
  @visibleForTesting
  static int passStartFrom(Iterable<(String, String)> transactions) {
    var start = 0;
    for (final (id, date) in transactions) {
      if (!id.contains(BillingConfig.pass)) continue;
      final ms = DateTime.tryParse(date)?.millisecondsSinceEpoch ?? 0;
      if (ms > start) start = ms;
    }
    return start;
  }

  @visibleForTesting
  static DateTime passEnd(int startMs) => _passEnd(startMs);

  @visibleForTesting
  static bool passActiveAt(int startMs, DateTime now) =>
      startMs > 0 && now.isBefore(_passEnd(startMs));

  static DateTime _passEnd(int startMs) =>
      DateTime.fromMillisecondsSinceEpoch(startMs)
          .add(const Duration(days: BillingConfig.passDays));

  static bool _passActive(int startMs) =>
      startMs > 0 && appClock().isBefore(_passEnd(startMs));

  /// Active entitlement granted by a product other than the pass
  /// (legacy subscriptions or lifetime).
  bool _hasOtherEntitlement(CustomerInfo info) {
    final e = info.entitlements.active[BillingConfig.entitlement];
    return e != null && !e.productIdentifier.contains(BillingConfig.pass);
  }

  Future<void> refreshOfferings() async {
    if (!state.configured) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final offerings = await Purchases.getOfferings();
      state = state.copyWith(
        current: offerings.current,
        welcome: offerings.all[BillingConfig.welcomeOffering],
        loading: false,
      );
    } catch (_) {
      state = state.copyWith(loading: false, error: 'offerings');
    }
  }

  /// Returns true when the purchase unlocked pro.
  Future<bool> buy(Package package) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      state = state.copyWith(
        loading: false,
        error: code == PurchasesErrorCode.purchaseCancelledError
            ? null
            : 'purchase',
      );
      return false;
    }
  }

  Future<bool> restore() async {
    if (!state.configured) return false;
    state = state.copyWith(loading: true, clearError: true);
    try {
      _apply(await Purchases.restorePurchases());
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException {
      state = state.copyWith(loading: false, error: 'restore');
      return false;
    }
  }
}

final billingProvider = NotifierProvider<BillingNotifier, BillingState>(
  BillingNotifier.new,
);
