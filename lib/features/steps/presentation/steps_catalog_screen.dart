import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/core/widgets/empty_state.dart';
import 'package:want2dance/features/steps/state/steps_providers.dart';

class StepsCatalogScreen extends ConsumerStatefulWidget {
  const StepsCatalogScreen({super.key, required this.danceStyle});

  final DanceStyle danceStyle;

  @override
  ConsumerState<StepsCatalogScreen> createState() => _StepsCatalogScreenState();
}

class _StepsCatalogScreenState extends ConsumerState<StepsCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stepsAsync = ref.watch(
      stepsByStyleProvider((style: widget.danceStyle, query: _query)),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final accentColor = widget.danceStyle.danceCategory.accentColor;

    return Scaffold(
      appBar: AppBar(title: Text(widget.danceStyle.displayName)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddStepDialog,
        icon: const Icon(Icons.add),
        label: const Text('Dodaj krok'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Szukaj kroku...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        tooltip: 'Wyczyść wyszukiwanie',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: stepsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Nie udało się wczytać kroków',
                message: '$error',
              ),
              data: (steps) {
                if (steps.isEmpty) {
                  if (_query.trim().isNotEmpty) {
                    return EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Brak wyników',
                      message:
                          'Nie znaleziono kroków pasujących do „${_query.trim()}”.',
                      action: TextButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        child: const Text('Wyczyść filtr'),
                      ),
                    );
                  }
                  return EmptyState(
                    icon: Icons.directions_walk_rounded,
                    title: 'Brak kroków',
                    message:
                        'Dodaj pierwszy krok dla tańca ${widget.danceStyle.displayName}.',
                    action: FilledButton.icon(
                      onPressed: _showAddStepDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Dodaj krok'),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: steps.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final step = steps[index];
                    final snippet = step.notesPlainText.trim();
                    return Card(
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () => context.push('/steps/detail/${step.id}'),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 4,
                                height: snippet.isNotEmpty ? 40 : 28,
                                decoration: BoxDecoration(
                                  color: accentColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      step.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if (snippet.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        snippet.replaceAll('\n', ' '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color:
                                                  colorScheme.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Usuń krok',
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: colorScheme.error,
                                ),
                                onPressed: () => _confirmAndDeleteStep(step),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: colorScheme.outline,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddStepDialog() async {
    final createdName = await showDialog<String>(
      context: context,
      builder: (_) => const _AddStepDialog(),
    );

    if (createdName == null || !mounted) return;

    try {
      final step = await ref
          .read(stepsRepositoryProvider)
          .createStep(name: createdName, danceStyle: widget.danceStyle);

      if (!mounted) return;
      final router = GoRouter.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Dodano krok „${step.name}”.'),
          action: SnackBarAction(
            label: 'Otwórz',
            onPressed: () => router.push('/steps/detail/${step.id}'),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się dodać kroku: $error')),
      );
    }
  }

  Future<void> _confirmAndDeleteStep(DanceStep step) async {
    final repo = ref.read(stepsRepositoryProvider);
    List<String> details = const [];
    String message;

    try {
      final usages = await repo.getChoreographyUsages(step.id);
      if (!mounted) return;

      if (usages.isNotEmpty) {
        details = usages
            .map(
              (usage) =>
                  '${usage.choreographyName} (${_formatOccurrences(usage.occurrenceCount)})',
            )
            .toList();
        message =
            'Krok „${step.name}” jest używany w następujących choreografiach. '
            'Usunięcie go spowoduje wykreślenie kroku z tych choreografii oraz '
            'trwałe usunięcie wszystkich powiązanych notatek i nagrań wideo:';
      } else {
        message =
            'Czy na pewno chcesz usunąć krok „${step.name}”? '
            'Wszystkie jego notatki i powiązane nagrania wideo zostaną trwale usunięte.';
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nie udało się sprawdzić powiązań kroku: $error'),
        ),
      );
      return;
    }

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Usuń krok',
      message: message,
      details: details,
      confirmLabel: 'Usuń',
    );
    if (!confirmed || !mounted) return;

    try {
      final relativePaths = await repo.deleteStep(step.id);
      var fileCleanupFailed = false;
      try {
        await ref
            .read(videoStorageServiceProvider)
            .deleteVideoFiles(relativePaths);
      } catch (_) {
        fileCleanupFailed = true;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            fileCleanupFailed
                ? 'Usunięto krok „${step.name}”, ale nie wszystkie pliki wideo mogły zostać usunięte.'
                : 'Usunięto krok „${step.name}”.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się usunąć kroku: $error')),
      );
    }
  }

  static String _formatOccurrences(int count) {
    if (count == 1) return '1 użycie';
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count użycia';
    }
    return '$count użyć';
  }
}

class _AddStepDialog extends StatefulWidget {
  const _AddStepDialog();

  @override
  State<_AddStepDialog> createState() => _AddStepDialogState();
}

class _AddStepDialogState extends State<_AddStepDialog> {
  final TextEditingController _nameController = TextEditingController();
  String? _validationError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _nameController.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _validationError = 'Podaj nazwę kroku.');
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Dodaj krok'),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: 'Nazwa kroku',
          hintText: 'np. Chassé, Obroty naturalne...',
          errorText: _validationError,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Dodaj')),
      ],
    );
  }
}
