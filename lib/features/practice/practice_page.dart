import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../quiz/session.dart';

/// Category list with per-category mode choice (all / unseen / missed).
class PracticePage extends ConsumerWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider).value ?? const <QuizCategory>[];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('practiceTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final c in cats) _PracticeTile(category: c),
        ],
      ),
    );
  }
}

class _PracticeTile extends ConsumerWidget {
  const _PracticeTile({required this.category});
  final QuizCategory category;

  void _start(BuildContext context, WidgetRef ref, List<Question> pool,
      String suffix) {
    if (pool.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('emptyCategoryBody'))));
      return;
    }
    ref.read(progressProvider.notifier).setLastCategory(category.id);
    context.push(
      '/quiz',
      extra: QuizConfig(
        title: '${category.title}$suffix',
        questions: List.of(pool)..shuffle(),
        mode: QuizMode.practice,
        categoryId: category.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions =
        ref.watch(categoryQuestionsProvider(category.id)).value ?? const [];
    final progress = ref.watch(progressProvider);
    if (questions.isEmpty) {
      return Card(
        child: ListTile(
          title: Text(category.title),
          subtitle: Text(context.tr('comingSoon')),
          enabled: false,
        ),
      );
    }
    final unseen = questions
        .where((q) => !progress.attempts.containsKey(q.id))
        .toList();
    final missed =
        questions.where((q) => progress.missed.contains(q.id)).toList();
    final answered = questions.length - unseen.length;

    return Card(
      child: ExpansionTile(
        title: Text(category.title),
        subtitle: Text(
            '${questions.length}  ·  $answered/${questions.length} done  ·  ${missed.length} missed'),
        childrenPadding:
            const EdgeInsets.only(left: 16, right: 16, bottom: 12),
        children: [
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: questions.isEmpty ? 0 : answered / questions.length,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () => _start(context, ref, questions, ''),
                child: Text(context.tr('practiceAll')),
              ),
              OutlinedButton(
                onPressed: unseen.isEmpty
                    ? null
                    : () => _start(context, ref, unseen, ' · new'),
                child: Text(
                    '${context.tr('practiceUnseen')} (${unseen.length})'),
              ),
              OutlinedButton(
                onPressed: missed.isEmpty
                    ? null
                    : () => _start(context, ref, missed, ' · missed'),
                child: Text(
                    '${context.tr('practiceMissed')} (${missed.length})'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
