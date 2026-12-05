import 'package:flutter_test/flutter_test.dart';

import 'package:cdlprep/core/billing/billing.dart';

void main() {
  test('pass is a 90-day one-time product', () {
    expect(BillingConfig.pass, 'access_90day');
    expect(BillingConfig.passDays, 90);
  });
}
