import 'package:material_ui/material_ui.dart';

/// String table. All user-facing text goes through here so a locale
/// (e.g. Spanish) can be added later by adding one more map.
class Strings {
  Strings(this.code);
  final String code;

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  String t(String key, [Map<String, String> args = const {}]) {
    var value = (_table[code] ?? _table['en']!)[key] ?? _table['en']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  static const Map<String, Map<String, String>> _table = {
    'en': {
      'appName': 'CDL Prep',
      'tabHome': 'Home',
      'tabPractice': 'Practice',
      'tabExam': 'Exam',
      'tabReview': 'Review',
      'tabStats': 'Stats',
      'tabSettings': 'Settings',
      'pressBackAgain': 'Press back again to exit',

      // Onboarding
      'onboardingTitle': 'What are you preparing for?',
      'onboardingSubtitle':
          'Pick your target license class and endorsements. We will order your study plan around them.',
      'onboardingClass': 'License class',
      'classA': 'Class A',
      'classADesc': 'Combination vehicles, 26,001+ lbs GCWR',
      'classB': 'Class B',
      'classBDesc': 'Heavy straight trucks, 26,001+ lbs GVWR',
      'classC': 'Class C',
      'classCDesc': 'Smaller vehicles: hazmat or 16+ passengers',
      'onboardingEndorsements': 'Endorsements',
      'onboardingDone': 'Build my plan',

      // Home
      'homeGreeting': 'Ready to pass your CDL test?',
      'homeReadiness': 'Readiness',
      'homeOfBank': '{done} of {total} questions answered',
      'homeContinue': 'Continue',
      'homeDailyGoal': 'Daily goal',
      'homeDailyProgress': '{done} / {goal} today',
      'homeStreak': '{n}-day streak',
      'homeCategories': 'Study by category',
      'homeQuickExam': 'Exam simulator',
      'homeQuickMissed': 'Missed questions',
      'homeQuickBookmarks': 'Bookmarks',
      'homeQuickSearch': 'Search',
      'comingSoon': 'Coming soon',
      'sampleTag': 'Sample',
      'questionsCount': '{n} questions',

      // Practice
      'practiceTitle': 'Practice',
      'smartModes': 'Quick modes',
      'smartRandom': 'Random 20',
      'smartRandomSub': 'Mixed questions from every category',
      'smartHard': 'Hard questions',
      'smartHardSub': 'Questions you get wrong most often',
      'smartSaved': 'Saved questions',
      'smartSavedSub': 'Your bookmarks',
      'smartDiagnostic': 'Diagnostic test',
      'smartDiagnosticSub': '30 mixed questions, timed, no feedback until the end',
      'smartEmpty': 'Nothing here yet. Answer some questions first.',
      'homePassChance': 'Pass chance estimate',
      'homePassChanceNeed': 'Answer 20 questions to see your pass chance',
      'homePassChanceNote': 'Based on your accuracy and how much of the bank you covered. An estimate, not a prediction.',
      'practiceStart': 'Start practice',
      'practiceAll': 'All questions',
      'practiceUnseen': 'Unseen only',
      'practiceMissed': 'Previously missed',

      // Quiz
      'questionOf': 'Question {current} of {total}',
      'checkAnswer': 'Check',
      'nextQuestion': 'Next',
      'finishQuiz': 'Finish',
      'correctAnswer': 'Correct',
      'wrongAnswer': 'Incorrect',
      'explanation': 'Explanation',
      'sourceLabel': 'Source',
      'bookmark': 'Bookmark',
      'bookmarked': 'Bookmarked',
      'quitQuiz': 'End session?',
      'quitQuizBody': 'Your progress in this session will be lost.',
      'keepGoing': 'Keep going',
      'endSession': 'End session',
      'timeLeft': '{time} left',

      // Exam
      'examTitle': 'Exam simulator',
      'examSubtitle':
          'Timed, no feedback until the end. Passing score: {pct}%, like the real thing.',
      'examQuestions': '{n} questions',
      'examMinutes': '~{n} min',
      'examStart': 'Start exam',
      'examAllMixed': 'All categories mixed',

      // Results
      'resultsPassed': 'You passed',
      'resultsFailed': 'Keep practicing',
      'resultsScore': '{correct} / {total} correct',
      'resultsPct': '{pct}%',
      'resultsReview': 'Review answers',
      'resultsRetryMissed': 'Retry missed',
      'resultsNewSession': 'New session',
      'resultsBackHome': 'Back to home',
      'resultsTime': 'Time used: {time}',

      // Review
      'reviewMissed': 'Missed questions',
      'reviewBookmarks': 'Bookmarked',
      'reviewEmptyMissed': 'No missed questions. Nice work.',
      'reviewEmptyBookmarks': 'No bookmarks yet. Tap the bookmark icon on any question.',
      'reviewCleared': 'Removed from missed after two correct answers in a row',

      // Search
      'searchHint': 'Search questions, topics, rules...',
      'searchEmpty': 'No matches. Try another word.',

      // Stats
      'statsTitle': 'Your stats',
      'statsAnswered': 'Answered',
      'statsAccuracy': 'Accuracy',
      'statsByCategory': 'Accuracy by category',
      'statsExams': 'Exam history',
      'statsNoExams': 'No exams taken yet.',
      'statsPassed': 'Passed',
      'statsFailed': 'Failed',
      'statsBestCategory': 'Strongest topic',
      'statsWorstCategory': 'Needs work',

      // Settings
      'settingsTitle': 'Settings',
      'settingsTheme': 'Theme',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'settingsDailyGoal': 'Daily goal',
      'settingsDailyGoalSub': '{n} questions per day',
      'settingsReset': 'Reset all progress',
      'settingsResetConfirm': 'This deletes every answer, streak and exam result. Sure?',
      'settingsResetYes': 'Reset everything',
      'cancel': 'Cancel',
      'settingsShare': 'Share this app',
      'settingsRate': 'Rate the app',
      'settingsAbout': 'About & disclaimer',
      'settingsPrivacy': 'Privacy',
      'settingsPrivacyBody':
          'This app works fully offline. Your answers and progress never leave your phone. No account, no tracking.',
      'developedBy': 'Developed by RoidNet',
      'customAppPitch': 'Request a custom mobile app for your business',
      'contactWhatsapp': 'WhatsApp',
      'website': 'Website',
      'version': 'Version {v}',

      // Disclaimer
      'disclaimerTitle': 'About & disclaimer',
      'disclaimerBody':
          'CDL Prep contains practice questions written by RoidNet from public sources: '
          'US federal regulations (49 CFR) and FMCSA safety guidance. They are NOT official exam '
          'questions, and no one outside your state licensing agency knows the exact questions on '
          'your test.\n\nRules vary by state and change over time. Always confirm details with your '
          'state\'s official CDL manual and licensing agency before relying on them.\n\n'
          'Every question shows its source so you can verify it yourself.\n\n'
          'CDL Prep is an independent app. It is not affiliated with or endorsed by any government '
          'agency, FMCSA, AAMVA or a state DMV.',
      'disclaimerAccept': 'I understand',

      // Misc
      'ok': 'OK',
      'done': 'Done',
      'seeAll': 'See all',
      'emptyCategoryBody': 'Questions for this category are being written and will ship in an update.',
    },
  };
}

extension Tr on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}
