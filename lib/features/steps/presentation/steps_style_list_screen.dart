import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/widgets/dance_style_list_screen.dart';
import 'package:want2dance/features/steps/state/steps_providers.dart';

class StepsStyleListScreen extends ConsumerWidget {
  const StepsStyleListScreen({super.key, required this.category});

  final DanceCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = <DanceStyle, int?>{
      for (final style in category.styles)
        style: ref.watch(stepCountByStyleProvider(style)).valueOrNull,
    };

    return DanceStyleListScreen(
      category: category,
      title: 'Kroki — ${category.displayName}',
      onStyleTap: (style) =>
          context.push('/steps/${category.name}/${style.name}'),
      subtitleBuilder: (style) {
        final count = counts[style];
        if (count == null) return null;
        return formatPolishStepCount(count);
      },
    );
  }

  static String formatPolishStepCount(int count) {
    if (count == 0) return 'Brak kroków';
    if (count == 1) return '1 krok';
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count kroki';
    }
    return '$count kroków';
  }
}
