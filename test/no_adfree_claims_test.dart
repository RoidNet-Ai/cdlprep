import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

// Guard: no user-facing text may promise an ad-free experience.
final _banned = RegExp(
  r'ad[- ]?free|without ads|no ads|remove ads|hide (the )?banner|ads? removed'
  r'|sin anuncios|sin publicidad|quitar anuncios|eliminar anuncios'
  r'|reklams[ıi]z|reklamlar[ıi]? kald[ıi]r'
  r'|بدون إعلانات|بلا إعلانات|إزالة الإعلانات|إلغاء الإعلانات|إخفاء الإعلان',
  caseSensitive: false,
);

void main() {
  test('no ad-free claims in strings, store text or README', () {
    final files = <File>[];
    for (final dir in ['lib', 'store', 'assets']) {
      final d = Directory(dir);
      if (!d.existsSync()) continue;
      for (final e in d.listSync(recursive: true)) {
        if (e is File &&
            RegExp(r'\.(dart|md|txt|json|arb)$').hasMatch(e.path)) {
          files.add(e);
        }
      }
    }
    final readme = File('README.md');
    if (readme.existsSync()) files.add(readme);
    final hits = <String>[];
    for (final f in files) {
      final text = f.readAsStringSync();
      if (_banned.hasMatch(text)) hits.add(f.path);
    }
    expect(hits, isEmpty);
  });
}
