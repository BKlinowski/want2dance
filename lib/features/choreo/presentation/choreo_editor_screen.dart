import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/core/widgets/empty_state.dart';
import 'package:want2dance/features/choreo/data/choreo_repository.dart';
import 'package:want2dance/features/choreo/presentation/choreo_list_screen.dart';
import 'package:want2dance/features/choreo/presentation/widgets/choreo_notes_and_videos_tab.dart';
import 'package:want2dance/features/choreo/state/choreo_providers.dart';

class ChoreoEditorScreen extends ConsumerStatefulWidget {
  const ChoreoEditorScreen({super.key, required this.choreographyId});

  final int choreographyId;

  @override
  ConsumerState<ChoreoEditorScreen> createState() => _ChoreoEditorScreenState();
}

class _ChoreoEditorScreenState extends ConsumerState<ChoreoEditorScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ChoreoNotesAndVideosTabState> _notesTabKey =
      GlobalKey<ChoreoNotesAndVideosTabState>();
  late final TabController _tabController;
  List<ChoreographyStepEntry>? _optimisticEntries;
  bool _hasUnsavedNotes = false;
  bool _isAllowingPop = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handlePopAttempt() async {
    final notesState = _notesTabKey.currentState;
    if (_hasUnsavedNotes && notesState != null) {
      final saved = await notesState.saveNotes(showFeedback: false);
      if (!mounted) return;
      if (!saved) {
        final discard = await showConfirmDialog(
          context: context,
          title: 'Nie udało się zapisać notatek',
          message: 'Czy na pewno chcesz wyjść bez zapisywania zmian?',
          confirmLabel: 'Wyjdź',
        );
        if (!discard || !mounted) return;
      }
    }
    setState(() => _isAllowingPop = true);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/choreo');
    }
  }

  List<ChoreographyStepEntry> _effectiveEntries(
    List<ChoreographyStepEntry> incoming,
  ) {
    final optimistic = _optimisticEntries;
    if (optimistic == null) {
      return incoming;
    }
    if (optimistic.length != incoming.length) {
      return incoming;
    }
    final incomingById = {for (final entry in incoming) entry.entryId: entry};
    final merged = <ChoreographyStepEntry>[];
    for (final entry in optimistic) {
      final fresh = incomingById[entry.entryId];
      if (fresh == null) {
        return incoming;
      }
      merged.add(fresh);
    }
    return merged;
  }

  bool _sameOrder(
    List<ChoreographyStepEntry> a,
    List<ChoreographyStepEntry> b,
  ) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i].entryId != b[i].entryId) {
        return false;
      }
    }
    return true;
  }

  void _showSnackBar(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _renameChoreography(Choreography choreo) async {
    final newName = await showChoreographyNameDialog(
      context: context,
      title: 'Zmień nazwę',
      confirmLabel: 'Zapisz',
      initialValue: choreo.name,
    );
    if (newName == null || newName == choreo.name || !mounted) {
      return;
    }

    try {
      await ref
          .read(choreoRepositoryProvider)
          .renameChoreography(id: choreo.id, name: newName);
    } catch (_) {
      _showSnackBar('Nie udało się zmienić nazwy choreografii.');
    }
  }

  Future<void> _deleteChoreography(Choreography choreo) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Usunąć choreografię?',
      message: 'Choreografia „${choreo.name}” zostanie trwale usunięta.',
      confirmLabel: 'Usuń',
    );
    if (!confirmed || !mounted) {
      return;
    }

    try {
      final videoPaths = await ref
          .read(choreoRepositoryProvider)
          .deleteChoreography(choreo.id);
      if (videoPaths.isNotEmpty) {
        await ref
            .read(videoStorageServiceProvider)
            .deleteVideoFiles(videoPaths);
      }
      if (!mounted) {
        return;
      }
      setState(() => _isAllowingPop = true);
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/choreo');
      }
    } catch (_) {
      _showSnackBar('Nie udało się usunąć choreografii.');
    }
  }

  Future<void> _removeStepEntry(ChoreographyStepEntry entry) async {
    try {
      await ref
          .read(choreoRepositoryProvider)
          .removeChoreographyStep(entry.entryId);
      _showSnackBar('Usunięto z choreografii: ${entry.step.name}');
    } catch (_) {
      _showSnackBar('Nie udało się usunąć kroku z choreografii.');
    }
  }

  Future<void> _onReorder(
    List<ChoreographyStepEntry> current,
    int oldIndex,
    int newIndex,
  ) async {
    var targetIndex = newIndex;
    if (oldIndex < targetIndex) {
      targetIndex -= 1;
    }
    if (oldIndex == targetIndex) {
      return;
    }

    final reordered = List<ChoreographyStepEntry>.from(current);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(targetIndex, moved);

    setState(() {
      _optimisticEntries = reordered;
    });

    try {
      await ref
          .read(choreoRepositoryProvider)
          .reorderChoreographySteps(
            choreographyId: widget.choreographyId,
            orderedEntryIds: reordered.map((entry) => entry.entryId).toList(),
          );
    } catch (_) {
      if (mounted) {
        setState(() {
          _optimisticEntries = null;
        });
      }
      _showSnackBar('Nie udało się zapisać kolejności kroków.');
    }
  }

  Future<void> _openAddStepSheet(Choreography choreo) async {
    final navigateToCatalog = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      clipBehavior: Clip.antiAlias,
      builder: (_) => _AddStepBottomSheet(
        choreographyId: choreo.id,
        danceStyle: choreo.danceStyle,
      ),
    );

    if (navigateToCatalog == true && mounted) {
      final style = choreo.danceStyle;
      context.go('/steps/${style.danceCategory.name}/${style.name}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final choreoAsync = ref.watch(
      choreographyByIdProvider(widget.choreographyId),
    );
    final stepsProvider = choreographyStepsProvider(widget.choreographyId);

    // Clear optimistic ordering once the stream emits the persisted order or
    // diverges due to an external add/remove.
    ref.listen<AsyncValue<List<ChoreographyStepEntry>>>(stepsProvider, (
      _,
      next,
    ) {
      final optimistic = _optimisticEntries;
      if (optimistic == null) {
        return;
      }
      next.whenData((incoming) {
        if (_sameOrder(incoming, optimistic) ||
            incoming.length != optimistic.length) {
          setState(() {
            _optimisticEntries = null;
          });
        }
      });
    });

    return choreoAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Choreografia')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: const Text('Choreografia')),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Błąd wczytywania',
          message: 'Nie udało się wczytać tej choreografii.',
        ),
      ),
      data: (choreo) {
        if (choreo == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Choreografia')),
            body: EmptyState(
              icon: Icons.search_off_rounded,
              title: 'Nie znaleziono choreografii',
              message: 'Ta choreografia mogła zostać usunięta.',
              action: FilledButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/choreo');
                  }
                },
                child: const Text('Wróć'),
              ),
            ),
          );
        }

        final stepsAsync = ref.watch(stepsProvider);
        final stepCount = stepsAsync.valueOrNull?.length;
        final subtitle = stepCount == null
            ? choreo.danceStyle.displayName
            : '${choreo.danceStyle.displayName} · ${formatChoreoStepCount(stepCount)}';
        final accentColor = choreo.danceStyle.danceCategory.accentColor;

        return PopScope(
          canPop: _isAllowingPop || !_hasUnsavedNotes,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              _handlePopAttempt();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    choreo.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Zmień nazwę',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _renameChoreography(choreo),
                ),
                IconButton(
                  tooltip: 'Usuń choreografię',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _deleteChoreography(choreo),
                ),
              ],
              bottom: TabBar(
                controller: _tabController,
                tabs: [
                  const Tab(
                    icon: Icon(Icons.format_list_numbered_rounded, size: 20),
                    text: 'Kroki',
                  ),
                  Tab(
                    icon: const Icon(Icons.video_library_outlined, size: 20),
                    text: _hasUnsavedNotes
                        ? 'Notatki i wideo*'
                        : 'Notatki i wideo',
                  ),
                ],
              ),
            ),
            floatingActionButton: _tabController.index == 0
                ? FloatingActionButton.extended(
                    onPressed: () => _openAddStepSheet(choreo),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Dodaj krok'),
                  )
                : null,
            body: TabBarView(
              controller: _tabController,
              children: [
                stepsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Błąd wczytywania',
                    message: 'Nie udało się pobrać kroków choreografii.',
                  ),
                  data: (incoming) {
                    final entries = _effectiveEntries(incoming);
                    if (entries.isEmpty) {
                      return EmptyState(
                        icon: Icons.directions_walk_rounded,
                        title: 'Brak kroków w choreografii',
                        message:
                            'Dodaj kroki z katalogu ${choreo.danceStyle.displayName}, '
                            'aby ułożyć kolejność.',
                      );
                    }

                    return ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                      buildDefaultDragHandles: false,
                      itemCount: entries.length,
                      onReorder: (oldIndex, newIndex) =>
                          _onReorder(entries, oldIndex, newIndex),
                      proxyDecorator: (child, index, animation) {
                        return AnimatedBuilder(
                          animation: animation,
                          builder: (context, child) {
                            final t = Curves.easeInOut.transform(
                              animation.value,
                            );
                            final elevation = lerpDouble(0, 8, t) ?? 0;
                            return Material(
                              color: Colors.transparent,
                              elevation: elevation,
                              borderRadius: BorderRadius.circular(16),
                              child: child,
                            );
                          },
                          child: child,
                        );
                      },
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Padding(
                          // Keyed by occurrence entryId so duplicate steps reorder cleanly.
                          key: ValueKey(entry.entryId),
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ChoreoStepTile(
                            entry: entry,
                            displayIndex: index + 1,
                            reorderIndex: index,
                            accentColor: accentColor,
                            onTap: () =>
                                context.push('/steps/detail/${entry.step.id}'),
                            onRemove: () => _removeStepEntry(entry),
                          ),
                        );
                      },
                    );
                  },
                ),
                ChoreoNotesAndVideosTab(
                  key: _notesTabKey,
                  choreography: choreo,
                  onDirtyChanged: (dirty) {
                    if (mounted && _hasUnsavedNotes != dirty) {
                      setState(() => _hasUnsavedNotes = dirty);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChoreoStepTile extends StatelessWidget {
  const _ChoreoStepTile({
    required this.entry,
    required this.displayIndex,
    required this.reorderIndex,
    required this.accentColor,
    required this.onTap,
    required this.onRemove,
  });

  final ChoreographyStepEntry entry;
  final int displayIndex;
  final int reorderIndex;
  final Color accentColor;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final stepIcon = resolveChoreoStepIcon(entry.step.iconKey);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$displayIndex',
                  style: textTheme.labelLarge?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (stepIcon != null) ...[
                const SizedBox(width: 10),
                Icon(stepIcon, size: 20, color: accentColor),
              ],
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  entry.step.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Usuń z choreografii',
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
                onPressed: onRemove,
              ),
              ReorderableDragStartListener(
                index: reorderIndex,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: colorScheme.onSurfaceVariant,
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

class _AddStepBottomSheet extends ConsumerStatefulWidget {
  const _AddStepBottomSheet({
    required this.choreographyId,
    required this.danceStyle,
  });

  final int choreographyId;
  final DanceStyle danceStyle;

  @override
  ConsumerState<_AddStepBottomSheet> createState() =>
      _AddStepBottomSheetState();
}

class _AddStepBottomSheetState extends ConsumerState<_AddStepBottomSheet> {
  final _searchController = TextEditingController();
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSheetSnackBar(String message) {
    _scaffoldMessengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _addStep(DanceStep step) async {
    try {
      await ref
          .read(choreoRepositoryProvider)
          .addStepToChoreography(
            choreographyId: widget.choreographyId,
            stepId: step.id,
          );
      if (!mounted) {
        return;
      }
      _showSheetSnackBar('Dodano: ${step.name}');
    } catch (_) {
      if (!mounted) {
        return;
      }
      _showSheetSnackBar('Nie udało się dodać kroku.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final stepsAsync = ref.watch(
      choreoAvailableStepsProvider((style: widget.danceStyle, query: _query)),
    );
    final accentColor = widget.danceStyle.danceCategory.accentColor;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsetsBottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: sheetHeight),
        // Nested ScaffoldMessenger ensures SnackBars appear above the modal sheet.
        child: ScaffoldMessenger(
          key: _scaffoldMessengerKey,
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            backgroundColor: Colors.transparent,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dodaj krok',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              widget.danceStyle.displayName,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Zamknij',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Szukaj kroku...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Wyczyść',
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: stepsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => const EmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'Błąd wczytywania',
                      message: 'Nie udało się pobrać kroków z katalogu.',
                    ),
                    data: (steps) {
                      if (steps.isEmpty) {
                        if (_query.trim().isNotEmpty) {
                          return EmptyState(
                            icon: Icons.search_off_rounded,
                            title: 'Brak wyników',
                            message:
                                'Nie znaleziono kroków pasujących do '
                                '„${_query.trim()}”.',
                          );
                        }

                        return EmptyState(
                          icon: Icons.directions_walk_rounded,
                          title: 'Brak kroków w katalogu',
                          message:
                              'Najpierw dodaj kroki dla tańca '
                              '${widget.danceStyle.displayName}.',
                          action: FilledButton.icon(
                            onPressed: () => Navigator.of(context).pop(true),
                            icon: const Icon(Icons.open_in_new_rounded),
                            label: const Text('Przejdź do kroków'),
                          ),
                        );
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: steps.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final step = steps[index];
                          final stepIcon = resolveChoreoStepIcon(step.iconKey);
                          return Card(
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: InkWell(
                              onTap: () => _addStep(step),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    if (stepIcon != null) ...[
                                      Icon(
                                        stepIcon,
                                        size: 20,
                                        color: accentColor,
                                      ),
                                      const SizedBox(width: 12),
                                    ],
                                    Expanded(
                                      child: Text(
                                        step.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.add_circle_outline_rounded,
                                      color: accentColor,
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
          ),
        ),
      ),
    );
  }
}
