import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

// Guard: no user-facing text may promise an ad-free experience.
//
// The scan reads shipped text, not source code. A Dart comment is not shown to
// anyone, so a comment that discusses the rule - or quotes a phrase it bans -
// must not trip the guard; before this it did, and a doc comment in
// lib/core/ads/ad_config.dart was reworded on 19 December to get a green tick
// that the guard was never protecting. README and asset text are kept as they
// are: there the text is the content.
final _banned = RegExp(
  r'ad[- ]?free|without ads|no ads|remove ads|hide (the )?banner|ads? removed'
  r'|sin anuncios|sin publicidad|quitar anuncios|eliminar anuncios'
  r'|reklams[ıi]z|reklamlar[ıi]? kald[ıi]r'
  r'|بدون إعلانات|بلا إعلانات|إزالة الإعلانات|إلغاء الإعلانات|إخفاء الإعلان',
  caseSensitive: false,
);

/// The file with its Dart comments removed, so the scan sees only what a
/// reader could see. Strings are kept whole: a comment marker inside a string
/// is text, not a comment.
String stripDartComments(String src) {
  final out = StringBuffer();
  var i = 0;
  String? quote; // the open quote, when inside a string
  while (i < src.length) {
    final c = src[i];
    final next = i + 1 < src.length ? src[i + 1] : '';
    if (quote != null) {
      out.write(c);
      if (c == r'\' && next.isNotEmpty) {
        out.write(next);
        i += 2;
        continue;
      }
      if (c == quote) quote = null;
      i++;
      continue;
    }
    if (c == '/' && next == '/') {
      while (i < src.length && src[i] != '\n') {
        i++;
      }
      continue;
    }
    if (c == '/' && next == '*') {
      i += 2;
      while (i + 1 < src.length && !(src[i] == '*' && src[i + 1] == '/')) {
        i++;
      }
      i = i + 2 < src.length ? i + 2 : src.length;
      continue;
    }
    if (c == "'" || c == '"') quote = c;
    out.write(c);
    i++;
  }
  return out.toString();
}

List<File> _shippedText(String root) {
  final files = <File>[];
  for (final dir in ['$root/lib', '$root/store', '$root/assets']) {
    final d = Directory(dir);
    if (!d.existsSync()) continue;
    for (final e in d.listSync(recursive: true)) {
      if (e is File &&
          RegExp(r'\.(dart|md|txt|json|arb)$').hasMatch(e.path)) {
        files.add(e);
      }
    }
  }
  final readme = File('$root/README.md');
  if (readme.existsSync()) files.add(readme);
  return files;
}

/// Paths whose shipped text promises an ad-free experience.
List<String> adFreeClaims(String root) {
  final hits = <String>[];
  for (final f in _shippedText(root)) {
    final raw = f.readAsStringSync();
    final text = f.path.endsWith('.dart') ? stripDartComments(raw) : raw;
    if (_banned.hasMatch(text)) hits.add(f.path);
  }
  return hits;
}

void main() {
  test('no ad-free claims in shipped text', () {
    expect(adFreeClaims('.'), isEmpty);
  });

  test('a comment is not shipped text, a string is', () {
    final tmp = Directory.systemTemp.createTempSync('adfree');
    addTearDown(() => tmp.deleteSync(recursive: true));
    Directory('${tmp.path}/lib').createSync();

    File('${tmp.path}/lib/comment.dart').writeAsStringSync('''
// This screen has no ads, and the copy must never say "ad-free".
/* Block comment: without ads. */
const String keep = 'the rule lives in the guard';
''');
    expect(adFreeClaims(tmp.path), isEmpty,
        reason: 'a comment is not shown to anyone');

    File('${tmp.path}/lib/claim.dart').writeAsStringSync('''
const String headline = 'No ads, ever';
''');
    expect(adFreeClaims(tmp.path), ['${tmp.path}/lib/claim.dart']);

    File('${tmp.path}/lib/url.dart').writeAsStringSync('''
// https://example.com/docs - the comment marker inside a string is text
const String line = 'See https://example.com/x - no ads in this app';
''');
    expect(adFreeClaims(tmp.path), contains('${tmp.path}/lib/url.dart'),
        reason: 'a string keeps its whole line, so the claim after a URL is '
            'still found');
  });
}
