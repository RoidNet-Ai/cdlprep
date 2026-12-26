// STATUS 26 Dec 2026: these frames were re-cut upstream (4b04145) for a
// one-line change - the progress line read "106 questions - 2 done" and now
// reads "4 done". Regenerating them here wrote identical bytes. Note that this
// test has NO env gate: it runs on every `flutter test`, so when it breaks it
// is a plain red rather than a gated one.
// Screenshot generator. Run with:
//   flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/*.png and are uploaded by CI.
// NOT part of the default test run (goldens are generated, not compared).

import 'dart:convert';
import 'dart:io';

import 'package:cdlprep/features/exam/exam_page.dart';
import 'package:cdlprep/features/home/home_page.dart';
import 'package:cdlprep/features/quiz/quiz_page.dart';
import 'package:cdlprep/features/quiz/session.dart';
import 'package:cdlprep/features/stats/stats_page.dart';
import 'package:cdlprep/features/practice/practice_page.dart';
import 'package:cdlprep/features/search/search_page.dart';
import 'package:cdlprep/features/settings/settings_page.dart';
import 'package:cdlprep/core/l10n/explanation_text.dart';
import 'package:cdlprep/core/l10n/strings.dart';
import 'package:cdlprep/core/models/question.dart';
import 'package:cdlprep/core/data/question_repository.dart';
import 'package:cdlprep/core/state/app_state.dart';
import 'package:cdlprep/core/theme/app_theme.dart';
import 'package:cdlprep/core/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  Future<ByteData> b(String path) =>
      Future.value(File(path).readAsBytesSync().buffer.asByteData());
  final roboto = FontLoader('Roboto')
    ..addFont(b('test/fonts/Roboto-Regular.ttf'))
    ..addFont(b('test/fonts/Roboto-Medium.ttf'))
    ..addFont(b('test/fonts/Roboto-Bold.ttf'));
  await roboto.load();
  // Theme family is Almarai (bundled asset); without registering it,
  // Latin text renders as boxes in headless captures.
  for (final spec in {
    'Barlow': ['Regular', 'Medium', 'SemiBold', 'Bold'],
    'BarlowCondensed': ['Medium', 'SemiBold', 'Bold'],
  }.entries) {
    final l = FontLoader(spec.key);
    for (final w in spec.value) {
      l.addFont(
        b(
          'assets/fonts/${spec.key == 'Barlow' ? 'barlow' : 'barlow_condensed'}/${spec.key}-$w.ttf',
        ),
      );
    }
    await l.load();
  }
  final almarai = FontLoader('Almarai');
  for (final w in ['Light', 'Regular', 'Bold', 'ExtraBold']) {
    almarai.addFont(b('assets/fonts/almarai/Almarai-$w.ttf'));
  }
  await almarai.load();
  final naskh = FontLoader('NotoNaskh')
    ..addFont(b('test/fonts/NotoNaskhArabic-Regular.ttf'))
    ..addFont(b('test/fonts/NotoNaskhArabic-Bold.ttf'));
  await naskh.load();
  // The icon font is bundled with the harness, not read out of the SDK cache.
  // It used to load from $FLUTTER_ROOT behind existsSync, so a machine without
  // that file produced a frame with no icons that looked perfectly fine: the
  // picture is the proof, and the proof would have been lying. A missing file
  // fails here instead, naming the path.
  final icons = File('test/fonts/MaterialIcons-Regular.otf');
  if (!icons.existsSync()) {
    fail(
      'Screenshot harness font missing: ${icons.path}. The icon font is '
      'bundled in test/fonts/ so a run does not depend on the machine; commit '
      'the file or restore it from git history.',
    );
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(icons.readAsBytesSync().buffer.asByteData()))).load();
}

ThemeData _withArabic(ThemeData t) => t.copyWith(
    textTheme: t.textTheme.apply(fontFamilyFallback: const ['NotoNaskh']));

String _lang = 'en';

/// The category name the app itself shows in the language being captured.
/// Hardcoding it in English put "General Knowledge" over Spanish and Arabic
/// chrome in the quiz shots.
String _cat(String id, String fallback) {
  final v = Strings(_lang).t('cat_$id');
  return v == 'cat_$id' ? fallback : v;
}
Brightness _bright = Brightness.light;
// Preloaded bank data: provider futures backed by rootBundle never settle
// in the widget-test environment, so screens are fed through overrides.
List<QuizCategory> _preCats = const [];
List<Question> _preAll = const [];

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs,
) async {
  // Phone logical size (390x844 dp) at 3x so store-frame text reads
  // like a real phone, not a tablet.
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        // Translated explanations read straight from the bundled JSON.
        explanationsProvider.overrideWith((ref, lang) async {
          final f = File('assets/questions/i18n/$lang.json');
          if (!f.existsSync()) return const <String, String>{};
          return (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, v as String));
        }),
        categoriesProvider.overrideWith((ref) async => _preCats),
        allQuestionsProvider.overrideWith((ref) async => _preAll),
        categoryQuestionsProvider.overrideWith(
          (ref, id) async =>
              _preAll.where((q) => q.categoryId == id).toList(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: _withArabic(AppTheme.build(_bright)),
        locale: Locale(_lang),
        supportedLocales: const [Locale('en'), Locale('es'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    ),
  );
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
}


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The day the frames are drawn for. The app draws the day into its screens -
  // the streak, the daily count, the attempt date - so without a pinned day a
  // capture is a picture of the day it ran, and the goldens it is compared
  // against were recorded on a different one. That is why this check was red
  // every day: 01_home moved 0.21% when the day moved four months.
  setUp(() {
    appClock = () => DateTime(2026, 12, 18, 12);
  });
  tearDown(() {
    appClock = DateTime.now;
  });

  testWidgets('generate store screenshots', (tester) async {
    await _loadFonts();
    // Seed realistic progress so the home screenshot shows a live app.
    final today = appClock().toIso8601String().substring(0, 10);
    final demoAttempts = <String, int>{
      for (var i = 1; i <= 22; i++)
        'gk-${i.toString().padLeft(3, '0')}': 1,
      'ab-001': 1, 'ab-005': 1, 'ab-006': 1, 'ab-004': 1,
    };
    final demoCorrect = <String, int>{
      for (var i = 1; i <= 18; i++)
        'gk-${i.toString().padLeft(3, '0')}': 1,
      'ab-001': 1, 'ab-005': 1,
    };
    SharedPreferences.setMockInitialValues({
      'progress_v1': jsonEncode({
        'attempts': demoAttempts,
        'correct': demoCorrect,
        'missedStreak': {'gk-020': 0, 'gk-021': 0},
        'bookmarks': <String>[],
        'exams': <dynamic>[
          {
            'categoryId': 'mixed',
            'correct': 42,
            'total': 50,
            'passed': true,
            'secondsUsed': 1500,
            'dateIso': today,
          },
        ],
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
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;

    final repo = QuestionRepository(debugShuffleSeed: 42);
    final general = (await tester.runAsync(() => repo.questionsFor('general')))!;
    final hazmat = (await tester.runAsync(() => repo.questionsFor('hazmat')))!;
    _preCats = (await tester.runAsync(repo.categories))!;
    _preAll = (await tester.runAsync(repo.allQuestions))!;

    Future<void> shot(String name) => expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('screenshots/$_lang/$name.png'),
        );

    Future<void> answered(List<Question> qs, String cat, bool right) async {
      final q = qs.first;
      final pick = right ? q.answerIndex : (q.answerIndex + 1) % q.choices.length;
      final tiles = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_ChoiceTile');
      await tester.tap(tiles.at(pick));
      await tester.pumpAndSettle();
      // Let the translated-explanation asset finish loading before the shot.
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }

    // Warm the question cache so the first screen renders loaded data.
    await _pumpScreen(tester, const HomePage(), prefs);
    await _pumpScreen(tester, const HomePage(), prefs);

    for (final lang in ['en', 'ar', 'es']) {
      _lang = lang;
      _bright = Brightness.light;
      await _pumpScreen(tester, const HomePage(), prefs);
      await shot('01_home');

      // Rule 1b: a pass that asked for a language must show that language on screen.
      // A pass that rendered the app default instead did not run.
      if (_lang == 'ar') {
        expect(
            find
                .textContaining(RegExp(r"[\u0600-\u06FF]"))
                .evaluate()
                .isNotEmpty,
            isTrue,
            reason: 'SHOT_LANG=ar but nothing Arabic is on screen');
      }
      final qs = general.take(5).toList();
      final quiz = QuizConfig(
        title: _cat('general', 'General Knowledge'),
        questions: qs,
        mode: QuizMode.practice,
        categoryId: 'general',
      );
      await _pumpScreen(tester, QuizPage(config: quiz), prefs);
      await answered(qs, 'general', false);
      await shot('02_quiz');
      await _pumpScreen(tester, const ExamPage(), prefs);
      await shot('04_exam');
      await _pumpScreen(tester, const StatsPage(), prefs);
      await shot('05_stats');
      await _pumpScreen(tester, const PracticePage(), prefs);
      await shot('06_practice');

      _bright = Brightness.dark;
      final hq = hazmat.take(5).toList();
      await _pumpScreen(
          tester,
          QuizPage(
              config: QuizConfig(
                  title: _cat('hazmat', 'HazMat (H)'),
                  questions: hq,
                  mode: QuizMode.practice,
                  categoryId: 'hazmat')),
          prefs);
      await answered(hq, 'hazmat', true);
      await shot('07_dark_quiz');
      await _pumpScreen(tester, const HomePage(), prefs);
      await shot('08_dark_home');

      _bright = Brightness.light;
      await _pumpScreen(tester, const SearchPage(), prefs);
      await tester.enterText(find.byType(TextField), 'brake');
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)));
      await tester.pumpAndSettle();
      await shot('09_search');
      await _pumpScreen(tester, const SettingsPage(), prefs);
      await shot('10_settings');

      final dq = general.skip(7).take(5).toList();
      await _pumpScreen(
          tester,
          QuizPage(
              config: QuizConfig(
                  title: Strings(_lang).t('homeQuickDaily'),
                  questions: dq,
                  mode: QuizMode.practice,
                  categoryId: 'daily')),
          prefs);
      await answered(dq, 'daily', true);
      await shot('11_daily');
    }
  });
}
