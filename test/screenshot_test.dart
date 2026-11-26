// Screenshot generator. Run with:
//   flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/*.png and are uploaded by CI.
// NOT part of the default test run (goldens are generated, not compared).

import 'dart:io';

import 'package:cdlprep/features/home/home_page.dart';
import 'package:cdlprep/features/quiz/quiz_page.dart';
import 'package:cdlprep/features/quiz/session.dart';
import 'package:cdlprep/core/data/question_repository.dart';
import 'package:cdlprep/core/models/question.dart';
import 'package:cdlprep/core/state/app_state.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final files = {
    'Roboto': 'test/fonts/Roboto-Regular.ttf',
  };
  for (final e in files.entries) {
    final f = File(e.value);
    if (!f.existsSync()) continue;
    final loader = FontLoader(e.key)
      ..addFont(Future.value(f.readAsBytesSync().buffer.asByteData()));
    await loader.load();
  }
}

Future<void> _snap(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs,
  String name,
) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme:
              ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        ),
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('screenshots/$name.png'),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('generate store screenshots', (tester) async {
    await _loadFonts();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await _snap(tester, const HomePage(), prefs, '01_home');

    final repo = QuestionRepository();
    final general = await repo.questionsFor('general');
    final quiz = QuizConfig(
      title: 'General Knowledge',
      questions: general.take(5).toList(),
      mode: QuizMode.practice,
      categoryId: 'general',
    );
    await _snap(tester, QuizPage(config: quiz), prefs, '02_quiz');
  });
}
