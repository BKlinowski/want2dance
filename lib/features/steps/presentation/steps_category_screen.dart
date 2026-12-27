import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/widgets/style_card.dart';

class StepsCategoryScreen extends StatelessWidget {
  const StepsCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kroki')),
      body: SafeArea(
        child: Column(
          children: [
            for (final category in DanceCategory.values)
              Expanded(
                child: StyleCard(
                  title: category.displayName,
                  subtitle: _formatStyleCount(category.styles.length),
                  iconAsset: category.iconAsset,
                  gradientColors: category.gradientColors,
                  onTap: () => context.push('/steps/${category.name}'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _formatStyleCount(int count) {
    if (count == 1) return '1 taniec';
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count tańce';
    }
    return '$count tańców';
  }
}
