/// Question bank data models. The bank ships as offline JSON assets:
/// a manifest listing categories, and one JSON file per category.
class Question {
  const Question({
    required this.id,
    required this.categoryId,
    required this.question,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
    required this.source,
    this.sample = false,
  });

  final String id;
  final String categoryId;
  final String question;
  final List<String> choices;
  final int answerIndex;
  final String explanation;

  /// Human-readable source reference, e.g. "49 CFR §395.3(a)".
  final String source;

  /// True for the small dev fixture shipped before the full bank is ready.
  final bool sample;

  factory Question.fromJson(String categoryId, Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      categoryId: categoryId,
      question: json['q'] as String,
      choices: (json['choices'] as List<dynamic>).cast<String>(),
      answerIndex: json['answer'] as int,
      explanation: json['explanation'] as String,
      source: json['source'] as String,
      sample: json['sample'] as bool? ?? false,
    );
  }
}

class QuizCategory {
  const QuizCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.endorsement = false,
  });

  final String id;
  final String title;
  final String subtitle;

  /// Material icon name, mapped in the UI layer.
  final String icon;

  /// True for endorsement categories (Air Brakes is a restriction removal,
  /// the rest are endorsements); false for the core required tests.
  final bool endorsement;

  factory QuizCategory.fromJson(Map<String, dynamic> json) {
    return QuizCategory(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      icon: json['icon'] as String? ?? 'school',
      endorsement: json['endorsement'] as bool? ?? false,
    );
  }
}
