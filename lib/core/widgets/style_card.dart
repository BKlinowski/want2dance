import 'package:flutter/material.dart';

class StyleCard extends StatelessWidget {
  const StyleCard({
    super.key,
    required this.title,
    required this.iconAsset,
    required this.gradientColors,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final String iconAsset;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shadowColor: Colors.white.withValues(alpha: 0.2),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      elevation: 10,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          splashColor: Colors.white.withValues(alpha: 0.2),
          onTap: onTap,
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                ImageIcon(AssetImage(iconAsset), size: 96, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
