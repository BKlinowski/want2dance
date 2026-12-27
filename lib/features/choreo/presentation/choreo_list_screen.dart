import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/core/widgets/empty_state.dart';
import 'package:want2dance/features/choreo/state/choreo_providers.dart';

enum _ChoreoMenuAction { rename, delete }

/// Shows a validated dialog for creating or renaming a choreography.
Future<String?> showChoreographyNameDialog({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  String initialValue = '',
}) {
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => _ChoreographyNameDialog(
      title: title,
      confirmLabel: confirmLabel,
      initialValue: initialValue,
    ),
  );
}

class _ChoreographyNameDialog extends StatefulWidget {
  const _ChoreographyNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialValue,
  });

  final String title;
  final String confirmLabel;
  final String initialValue;

  @override
  State<_ChoreographyNameDialog> createState() =>
      _ChoreographyNameDialogState();
}

class _ChoreographyNameDialogState extends State<_ChoreographyNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Nazwa choreografii',
            hintText: 'Np. Układ turniejowy 1',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Podaj nazwę choreografii';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

class ChoreoListScreen extends ConsumerStatefulWidget {
  const ChoreoListScreen({super.key, required this.danceStyle});

  final DanceStyle danceStyle;

  @override
  ConsumerState<ChoreoListScreen> createState() => _ChoreoListScreenState();
}

class _ChoreoListScreenState extends ConsumerState<ChoreoListScreen> {
  List<Choreography>? _optimisticOrder;

  List<Choreography> _effectiveList(List<Choreography> incoming) {
    final optimistic = _optimisticOrder;
    if (optimistic == null) {
      return incoming;
    }
    if (optimistic.length != incoming.length) {
      return incoming;
    }
    final incomingById = {for (final item in incoming) item.id: item};
    final merged = <Choreography>[];
    for (final item in optimistic) {
      final fresh = incomingById[item.id];
      if (fresh == null) {
        return incoming;
      }
      merged.add(fresh);
    }
    return merged;
  }

  bool _sameOrder(List<Choreography> a, List<Choreography> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) {
        return false;
      }
    }
    return true;
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _createChoreography() async {
    final name = await showChoreographyNameDialog(
      context: context,
      title: 'Nowa choreografia',
      confirmLabel: 'Utwórz',
    );
    if (name == null || !mounted) {
      return;
    }

    try {
      await ref
          .read(choreoRepositoryProvider)
          .createChoreography(name: name, danceStyle: widget.danceStyle);
    } catch (_) {
      _showErrorSnackBar('Nie udało się utworzyć choreografii.');
    }
  }

  Future<void> _renameChoreography(Choreography choreo) async {
    final name = await showChoreographyNameDialog(
      context: context,
      title: 'Zmień nazwę',
      confirmLabel: 'Zapisz',
      initialValue: choreo.name,
    );
    if (name == null || name == choreo.name || !mounted) {
      return;
    }

    try {
      await ref
          .read(choreoRepositoryProvider)
          .renameChoreography(id: choreo.id, name: name);
    } catch (_) {
      _showErrorSnackBar('Nie udało się zmienić nazwy choreografii.');
    }
  }

  Future<void> _deleteChoreography(Choreography choreo) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Usunąć choreografię?',
      message:
          'Choreografia „${choreo.name}” zostanie trwale usunięta. '
          'Kroki w katalogu pozostaną nienaruszone.',
      confirmLabel: 'Usuń',
    );
    if (!confirmed || !mounted) {
      return;
    }

    try {
      await ref.read(choreoRepositoryProvider).deleteChoreography(choreo.id);
    } catch (_) {
      _showErrorSnackBar('Nie udało się usunąć choreografii.');
    }
  }

  Future<void> _onReorder(
    List<Choreography> current,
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

    final reordered = List<Choreography>.from(current);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(targetIndex, moved);

    setState(() {
      _optimisticOrder = reordered;
    });

    try {
      await ref
          .read(choreoRepositoryProvider)
          .reorderChoreographies(reordered.map((item) => item.id).toList());
    } catch (_) {
      if (mounted) {
        setState(() {
          _optimisticOrder = null;
        });
      }
      _showErrorSnackBar('Nie udało się zapisać kolejności choreografii.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = choreographiesByStyleProvider(widget.danceStyle);

    // Clear optimistic ordering once the stream emits the persisted order or
    // diverges due to an external add/delete.
    ref.listen<AsyncValue<List<Choreography>>>(provider, (_, next) {
      final optimistic = _optimisticOrder;
      if (optimistic == null) {
        return;
      }
      next.whenData((incoming) {
        if (_sameOrder(incoming, optimistic) ||
            incoming.length != optimistic.length) {
          setState(() {
            _optimisticOrder = null;
          });
        }
      });
    });

    final asyncChoreos = ref.watch(provider);
    final accentColor = widget.danceStyle.danceCategory.accentColor;

    return Scaffold(
      appBar: AppBar(title: Text(widget.danceStyle.displayName)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createChoreography,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nowa choreografia'),
      ),
      body: asyncChoreos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Błąd wczytywania',
          message: 'Nie udało się pobrać listy choreografii.',
        ),
        data: (incoming) {
          final choreos = _effectiveList(incoming);
          if (choreos.isEmpty) {
            return EmptyState(
              icon: Icons.queue_music_rounded,
              title: 'Brak choreografii',
              message:
                  'Dodaj pierwszą choreografię dla tańca '
                  '${widget.danceStyle.displayName}.',
              action: FilledButton.icon(
                onPressed: _createChoreography,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nowa choreografia'),
              ),
            );
          }

          return ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            buildDefaultDragHandles: false,
            itemCount: choreos.length,
            onReorder: (oldIndex, newIndex) =>
                _onReorder(choreos, oldIndex, newIndex),
            proxyDecorator: (child, index, animation) {
              return AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final t = Curves.easeInOut.transform(animation.value);
                  final elevation = lerpDouble(0, 8, t) ?? 0;
                  return Material(
                    color: Colors.transparent,
                    elevation: elevation,
                    borderRadius: BorderRadius.circular(20),
                    child: child,
                  );
                },
                child: child,
              );
            },
            itemBuilder: (context, index) {
              final choreo = choreos[index];
              return Padding(
                key: ValueKey(choreo.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: _ChoreographyCard(
                  choreography: choreo,
                  danceStyle: widget.danceStyle,
                  accentColor: accentColor,
                  index: index,
                  onTap: () => context.push('/choreo/edit/${choreo.id}'),
                  onRename: () => _renameChoreography(choreo),
                  onDelete: () => _deleteChoreography(choreo),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ChoreographyCard extends StatelessWidget {
  const _ChoreographyCard({
    required this.choreography,
    required this.danceStyle,
    required this.accentColor,
    required this.index,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Choreography choreography;
  final DanceStyle danceStyle;
  final Color accentColor;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 4, 12),
          child: Row(
            children: [
              ReorderableDragStartListener(
                index: index,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.queue_music_rounded,
                  color: accentColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      choreography.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      danceStyle.displayName,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_ChoreoMenuAction>(
                tooltip: 'Więcej opcji',
                onSelected: (action) {
                  switch (action) {
                    case _ChoreoMenuAction.rename:
                      onRename();
                    case _ChoreoMenuAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: _ChoreoMenuAction.rename,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Zmień nazwę'),
                    ),
                  ),
                  PopupMenuItem(
                    value: _ChoreoMenuAction.delete,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: colorScheme.error,
                      ),
                      title: Text(
                        'Usuń',
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
