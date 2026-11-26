import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/question_repository.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/question.dart';
import '../../core/state/app_state.dart';
import '../quiz/session.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const Map<String, IconData> _icons = {
    'school': Icons.school,
    'air': Icons.air,
    'link': Icons.link,
    'checklist': Icons.checklist,
    'warning': Icons.warning_amber,
    'oil_barrel': Icons.oil_barrel,
    'alt_route': Icons.alt_route,
    'airline_seat_recline_normal': Icons.airline_seat_recline_normal,
    'directions_bus': Icons.directions_bus,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final cats = ref.watch(categoriesProvider).value ?? const <QuizCategory>[];
    final allAsync = ref.watch(allQuestionsProvider);
    final total = allAsync.value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/stats'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(context.tr('homeGreeting'),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(context.tr('homeReadiness'),
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      Text(
                        total == 0
                            ? '0%'
                            : '${(progress.answeredCount / total * 100).round()}%',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : progress.answeredCount / total,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('homeOfBank',
                      {'done': '${progress.answeredCount}', 'total': '$total'})),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    children: [
                      Text(context.tr('homeDailyProgress', {
                        'done': '${progress.todayCount}',
                        'goal': '${progress.dailyGoal}'
                      })),
                      Text(context.tr('homeStreak', {'n': '${progress.streak}'})),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.timer_outlined,
                  label: context.tr('homeQuickExam'),
                  onTap: () => context.push('/exam'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickAction(
                  icon: Icons.replay_outlined,
                  label: context.tr('homeQuickMissed'),
                  onTap: () => context.push('/review'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(context.tr('homeCategories'),
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final c in cats) _CategoryTile(category: c, icons: _icons),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 6),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category, required this.icons});
  final QuizCategory category;
  final Map<String, IconData> icons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questions =
        ref.watch(categoryQuestionsProvider(category.id)).value ?? const [];
    final progress = ref.watch(progressProvider);
    final answered =
        questions.where((q) => progress.attempts.containsKey(q.id)).length;
    final empty = questions.isEmpty;
    final allSample = questions.isNotEmpty && questions.every((q) => q.sample);

    return Card(
      child: ListTile(
        leading: Icon(icons[category.icon] ?? Icons.school,
            color: empty
                ? Theme.of(context).disabledColor
                : Theme.of(context).colorScheme.primary),
        title: Row(
          children: [
            Flexible(child: Text(category.title)),
            if (allSample) ...[
              const SizedBox(width: 6),
              Chip(
                label: Text(context.tr('sampleTag')),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
        subtitle: Text(empty
            ? context.tr('comingSoon')
            : context.tr('questionsCount', {'n': '${questions.length}'}) +
                (answered > 0 ? '  ·  $answered done' : '')),
        trailing: empty ? null : const Icon(Icons.chevron_right),
        onTap: empty
            ? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(context.tr('emptyCategoryBody'))))
            : () {
                ref
                    .read(progressProvider.notifier)
                    .setLastCategory(category.id);
                context.push(
                  '/quiz',
                  extra: QuizConfig(
                    title: category.title,
                    questions: List.of(questions)..shuffle(),
                    mode: QuizMode.practice,
                    categoryId: category.id,
                  ),
                );
              },
      ),
    );
  }
}