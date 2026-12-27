import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/widgets/dance_style_list_screen.dart';
import 'package:want2dance/features/choreo/state/choreo_providers.dart';

class ChoreoStyleListScreen extends ConsumerWidget {
  const ChoreoStyleListScreen({super.key, required this.category});

  final DanceCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = <DanceStyle, AsyncValue<int>>{
      for (final style in category.styles)
        style: ref.watch(choreoCountByStyleProvider(style)),
    };

    return DanceStyleListScreen(
      category: category,
      title: category.displayName,
      subtitleBuilder: (style) {
        final asyncCount = counts[style];
        if (asyncCount == null) {
          return null;
        }
        return asyncCount.when(
          data: formatChoreoCount,
          loading: () => null,
          error: (_, _) => null,
        );
      },
      onStyleTap: (style) =>
          context.push('/choreo/${category.name}/${style.name}'),
    );
  }
}
