import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

// Guard: the correct choice must not be the longest option too often.
void main() {
  test('correct answer is the longest option in at most 45% of questions', () {
    var total = 0;
    var longest = 0.0;
    for (final f in Directory('assets/questions').listSync()) {
      if (f is! File || !f.path.endsWith('.json') || f.path.contains('manifest')) continue;
      final qs = (jsonDecode(f.readAsStringSync())['questions'] as List);
      for (final q in qs) {
        final lens = (q['choices'] as List).map((c) => (c as String).length).toList();
        final m = lens.reduce((a, b) => a > b ? a : b);
        final a = lens[q['answer'] as int];
        if (a == m) longest += lens.where((l) => l == m).length == 1 ? 1 : 0.5;
        total++;
      }
    }
    expect(longest / total, lessThanOrEqualTo(0.45));
  });
}
