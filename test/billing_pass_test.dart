import 'package:flutter_test/flutter_test.dart';

import 'package:cdlprep/core/billing/billing.dart';

void main() {
  const pid = 'com.roidnet.cdlprep.access_90day:base';
  final bought = DateTime.utc(2026, 1, 10, 12);
  final start = BillingNotifier.passStartFrom([
    (pid, bought.toIso8601String()),
  ]);

  test('pass is a 90-day one-time product', () {
    expect(BillingConfig.pass, 'access_90day');
    expect(BillingConfig.passDays, 90);
  });

  test('purchase date comes from the store transaction', () {
    expect(start, bought.millisecondsSinceEpoch);
    // Other products are ignored; empty list gives no pass (fresh install
    // before any purchase).
    expect(
      BillingNotifier.passStartFrom([('other', bought.toIso8601String())]),
      0,
    );
    expect(BillingNotifier.passStartFrom(const []), 0);
    expect(BillingNotifier.passStartFrom([(pid, 'garbage')]), 0);
  });

  test('access granted before expiry, lapses 90 days after purchase', () {
    expect(BillingNotifier.passActiveAt(start, bought), isTrue);
    expect(
      BillingNotifier.passActiveAt(
        start,
        bought.add(const Duration(days: 89, hours: 23)),
      ),
      isTrue,
    );
    expect(
      BillingNotifier.passActiveAt(start, bought.add(const Duration(days: 90))),
      isFalse,
    );
    expect(
      BillingNotifier.passActiveAt(
        start,
        bought.add(const Duration(days: 400)),
      ),
      isFalse,
    );
    expect(
      BillingNotifier.passEnd(start)
          .isAtSameMomentAs(bought.add(const Duration(days: 90))),
      isTrue,
    );
  });

  test('restore or reinstall: same date re-derived, not reset to now', () {
    // Restore returns the original transaction; the date is the old one.
    final restored = BillingNotifier.passStartFrom([
      (pid, bought.toIso8601String()),
    ]);
    expect(restored, start);
    final later = bought.add(const Duration(days: 95));
    expect(BillingNotifier.passActiveAt(restored, later), isFalse);
  });

  test('repurchase after expiry uses the newest purchase date', () {
    final again = bought.add(const Duration(days: 100));
    final s = BillingNotifier.passStartFrom([
      (pid, bought.toIso8601String()),
      (pid, again.toIso8601String()),
    ]);
    expect(s, again.millisecondsSinceEpoch);
    expect(
      BillingNotifier.passActiveAt(s, again.add(const Duration(days: 10))),
      isTrue,
    );
  });

  test('no pass on record means no pass access', () {
    expect(BillingNotifier.passActiveAt(0, bought), isFalse);
  });
}
