// Screenshot generator. Run with:
//   flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/*.png and are uploaded by CI.
// NOT part of the default test run (goldens are generated, not compared).

import 'dart:convert';
import 'dart:io';

import 'package:cdlprep/features/home/home_page.dart';
import 'package:cdlprep/features/quiz/quiz_page.dart';
import 'package:cdlprep/features/quiz/session.dart';
import 'package:cdlprep/core/data/question_repository.dart';
import 'package:cdlprep/core/state/app_state.dart';
import 'package:cdlprep/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  final files = {
    'Roboto': 'test/fonts/Roboto-Regular.ttf',
    // Bundled with the Flutter SDK so icons render in goldens.
    'MaterialIcons':
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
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
        theme: AppTheme.build(Brightness.light),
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
    // Seed realistic progress so the home screenshot shows a live app.
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final demoAttempts = <String, int>{
      for (var i = 1; i <= 22; i++)
        'gk-${i.toString().padLeft(3, '0')}': 1,
      'ab-001': 1, 'ab-002': 1, 'ab-003': 1, 'ab-004': 1,
    };
    final demoCorrect = <String, int>{
      for (var i = 1; i <= 18; i++)
        'gk-${i.toString().padLeft(3, '0')}': 1,
      'ab-001': 1, 'ab-002': 1,
    };
    SharedPreferences.setMockInitialValues({
      'progress_v1': jsonEncode({
        'attempts': demoAttempts,
        'correct': demoCorrect,
        'missedStreak': {'gk-020': 0, 'gk-021': 0},
        'bookmarks': <String>[],
        'exams': <dynamic>[],
        'daily': {today: 14},
        'themeCode': 'system',
        'dailyGoal': 20,
        'onboarded': true,
        'targetClass': 'A',
        'endorsements': <String>[],
        'disclaimerAccepted': true,
        'lastCategory': 'general',
      }),
    });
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
