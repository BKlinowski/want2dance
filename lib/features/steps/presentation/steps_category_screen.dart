import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/widgets/empty_state.dart';
import 'package:want2dance/features/steps/presentation/steps_style_list_screen.dart';
import 'package:want2dance/features/steps/state/steps_providers.dart';

class StepsCategoryScreen extends ConsumerStatefulWidget {
  const StepsCategoryScreen({super.key});

  @override
  ConsumerState<StepsCategoryScreen> createState() =>
      _StepsCategoryScreenState();
}

class _StepsCategoryScreenState extends ConsumerState<StepsCategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  DanceCategory? _selectedCategory;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalStepsAsync = ref.watch(
      allStepsProvider((category: null, query: '')),
    );
    final filteredStepsAsync = ref.watch(
      allStepsProvider((category: _selectedCategory, query: _query)),
    );
    final totalCount = totalStepsAsync.valueOrNull?.length;
    final hasQuery = _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog kroków'),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: totalCount != null
                      ? 'Szukaj w $totalCount krokach…'
                      : 'Szukaj kroku…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: hasQuery
                      ? IconButton(
                          tooltip: 'Wyczyść wyszukiwanie',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<DanceCategory?>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<DanceCategory?>(
                      value: null,
                      label: Text('Wszystkie'),
                    ),
                    ButtonSegment<DanceCategory?>(
                      value: DanceCategory.st,
                      label: Text('Standard'),
                    ),
                    ButtonSegment<DanceCategory?>(
                      value: DanceCategory.la,
                      label: Text('Łacina'),
                    ),
                  ],
                  selected: {_selectedCategory},
                  onSelectionChanged: (selection) {
                    setState(() => _selectedCategory = selection.first);
                  },
                ),
              ),
            ),
            Expanded(
              child: hasQuery
                  ? _SearchResultsList(
                      stepsAsync: filteredStepsAsync,
                      query: _query,
                    )
                  : _GroupedDancesList(
                      selectedCategory: _selectedCategory,
                      allStepsAsync: totalStepsAsync,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupedDancesList extends StatelessWidget {
  const _GroupedDancesList({
    required this.selectedCategory,
    required this.allStepsAsync,
  });

  final DanceCategory? selectedCategory;
  final AsyncValue<List<DanceStep>> allStepsAsync;

  @override
  Widget build(BuildContext context) {
    final countsByStyle = <DanceStyle, int>{};
    final allSteps = allStepsAsync.valueOrNull;
    if (allSteps != null) {
      for (final step in allSteps) {
        countsByStyle[step.danceStyle] =
            (countsByStyle[step.danceStyle] ?? 0) + 1;
      }
    }

    final categories = selectedCategory != null
        ? [selectedCategory!]
        : DanceCategory.values;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        for (final category in categories) ...[
          _CategorySectionHeader(
            category: category,
            stepCount: allSteps == null
                ? null
                : category.styles.fold<int>(
                    0,
                    (sum, style) => sum + (countsByStyle[style] ?? 0),
                  ),
          ),
          const SizedBox(height: 8),
          for (final style in category.styles) ...[
            _DanceCatalogTile(
              style: style,
              stepCount: allSteps == null ? null : (countsByStyle[style] ?? 0),
              onTap: () =>
                  context.push('/steps/${category.name}/${style.name}'),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _CategorySectionHeader extends StatelessWidget {
  const _CategorySectionHeader({
    required this.category,
    required this.stepCount,
  });

  final DanceCategory category;
  final int? stepCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: category.accentColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            category.displayName,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
          const Spacer(),
          if (stepCount != null)
            Text(
              StepsStyleListScreen.formatPolishStepCount(stepCount!),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

class _DanceCatalogTile extends StatelessWidget {
  const _DanceCatalogTile({
    required this.style,
    required this.stepCount,
    required this.onTap,
  });

  final DanceStyle style;
  final int? stepCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final accent = style.danceCategory.accentColor;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: accent.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 5, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              style.displayName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if (stepCount != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                StepsStyleListScreen.formatPolishStepCount(
                                  stepCount!,
                                ),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({required this.stepsAsync, required this.query});

  final AsyncValue<List<DanceStep>> stepsAsync;
  final String query;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return stepsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Nie udało się wyszukać kroków',
        message: error.toString(),
      ),
      data: (steps) {
        if (steps.isEmpty) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: 'Brak wyników',
            message: 'Nie znaleziono kroków pasujących do „${query.trim()}”.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          itemCount: steps.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final step = steps[index];
            final accent = step.category.accentColor;
            final snippet = step.notesPlainText.trim();

            return Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: InkWell(
                onTap: () => context.push('/steps/detail/${step.id}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                step.danceStyle.displayName,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                            if (snippet.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                snippet,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
