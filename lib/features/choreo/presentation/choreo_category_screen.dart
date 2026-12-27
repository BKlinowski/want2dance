import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/widgets/style_card.dart';

class ChoreoCategoryScreen extends StatelessWidget {
  const ChoreoCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choreografie'),
        actions: [
          IconButton(
            tooltip: 'Kopia zapasowa',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            for (final category in DanceCategory.values)
              Expanded(
                child: StyleCard(
                  title: category.displayName,
                  subtitle: '${category.styles.length} tańców',
                  iconAsset: category.iconAsset,
                  gradientColors: category.gradientColors,
                  onTap: () => context.push('/choreo/${category.name}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
