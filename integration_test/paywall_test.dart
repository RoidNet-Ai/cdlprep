import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cdlprep/app.dart';
import 'package:cdlprep/core/state/app_state.dart';

Future<void> pumpFor(WidgetTester t, int seconds) async {
  for (var i = 0; i < seconds * 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump(const Duration(milliseconds: 250));
  }
}

Future<bool> waitFor(WidgetTester t, Finder f, int seconds) async {
  for (var i = 0; i < seconds * 4; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump(const Duration(milliseconds: 250));
    if (f.evaluate().isNotEmpty) return true;
  }
  return false;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('paywall purchase (Test Store)', (t) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await t.runAsync(() async {
      final p = await SharedPreferences.getInstance();
      await p.setString('progress_v1', '{"onboarded":true,"disclaimerAccepted":true}');
      return p;
    });
    await t.pumpWidget(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs!)],
      child: const CdlPrepApp(),
    ));
    await pumpFor(t, 8);
    final ctx = t.element(find.byType(Navigator).first);
    GoRouter.of(ctx).go('/paywall');
    debugPrint('E2E_KEYLEN=${const String.fromEnvironment('RC_ANDROID_KEY').length}');
    try {
      final o = await t.runAsync(() => Purchases.getOfferings());
      debugPrint('E2E_OFFERINGS=${o!.all.keys.toList()} current=${o.current?.availablePackages.map((p) => p.identifier + '/' + p.storeProduct.identifier).toList()}');
    } catch (e) {
      debugPrint('E2E_OFFERINGS_ERR=$e');
    }
    final retry = find.text('Try again');
    if (retry.evaluate().isNotEmpty) { await t.tap(retry); }
    final tile = find.text('90-day pass');
    final seen = await waitFor(t, tile, 40);
    debugPrint('E2E_PAYWALL_SHOWN=$seen');
    if (!seen) { debugPrint('E2E_TEXTS=${find.byType(Text).evaluate().map((e) => (e.widget as Text).data).toList()}'); }
    expect(seen, true);
    await t.tap(tile);
    await pumpFor(t, 1);
    final cont = find.text('Continue');
    await t.tap(cont);
    // Test Store dialog is native; the adb helper taps it.
    var closed = false;
    for (var i = 0; i < 90 * 4; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump(const Duration(milliseconds: 250));
      if (find.text('90-day pass').evaluate().isEmpty) {
        closed = true;
        break;
      }
    }
    debugPrint('E2E_PAYWALL_CLOSED_AFTER_PURCHASE=$closed');
    final info = await Purchases.getCustomerInfo();
    final uid = await Purchases.appUserID;
    debugPrint('E2E_APP_USER_ID=$uid');
    debugPrint('E2E_ACTIVE_ENTITLEMENTS=${info.entitlements.active.keys.toList()}');
    debugPrint(
        'E2E_TRANSACTIONS=${info.nonSubscriptionTransactions.map((x) => x.productIdentifier).toList()} SUBS=${info.activeSubscriptions}');
    expect(info.entitlements.active.containsKey('pro'), true);
  });
}
