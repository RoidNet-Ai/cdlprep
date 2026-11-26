import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  String _klass = 'A';
  final Set<String> _endorsements = {};

  static const _options = <String, String>{
    'airbrakes': 'Air Brakes',
    'combination': 'Combination Vehicles',
    'hazmat': 'HazMat (H)',
    'tanker': 'Tanker (N)',
    'doubles': 'Doubles/Triples (T)',
    'passenger': 'Passenger (P)',
    'schoolbus': 'School Bus (S)',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 16),
            Icon(Icons.local_shipping,
                size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(context.tr('onboardingTitle'),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(context.tr('onboardingSubtitle'),
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            Text(context.tr('onboardingClass'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            RadioGroup<String>(
              groupValue: _klass,
              onChanged: (v) => setState(() => _klass = v ?? 'A'),
              child: Column(
                children: [
                  for (final (code, title, desc) in [
                    ('A', context.tr('classA'), context.tr('classADesc')),
                    ('B', context.tr('classB'), context.tr('classBDesc')),
                    ('C', context.tr('classC'), context.tr('classCDesc')),
                  ])
                    Card(
                      child: RadioListTile<String>(
                        value: code,
                        title: Text(title),
                        subtitle: Text(desc),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(context.tr('onboardingEndorsements'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in _options.entries)
                  FilterChip(
                    label: Text(e.value),
                    selected: _endorsements.contains(e.key),
                    onSelected: (sel) => setState(() => sel
                        ? _endorsements.add(e.key)
                        : _endorsements.remove(e.key)),
                  ),
              ],
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: () async {
                await ref
                    .read(progressProvider.notifier)
                    .completeOnboarding(_klass, _endorsements);
                if (context.mounted) context.go('/disclaimer');
              },
              child: Text(context.tr('onboardingDone')),
            ),
          ],
        ),
      ),
    );
  }
}
