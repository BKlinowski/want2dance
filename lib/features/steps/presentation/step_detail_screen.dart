import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/database/tables.dart';
import 'package:want2dance/core/media/video_storage_service.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/core/widgets/empty_state.dart';
import 'package:want2dance/core/widgets/video_name_dialog.dart';
import 'package:want2dance/features/steps/presentation/widgets/step_video_player.dart';
import 'package:want2dance/features/steps/state/steps_providers.dart';

class StepDetailScreen extends ConsumerStatefulWidget {
  const StepDetailScreen({super.key, required this.stepId});

  final int stepId;

  @override
  ConsumerState<StepDetailScreen> createState() => _StepDetailScreenState();
}

class _StepDetailScreenState extends ConsumerState<StepDetailScreen> {
  final FocusNode _editorFocusNode = FocusNode();
  final ScrollController _editorScrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  final Map<String, Future<File>> _resolvedFileFutures = {};

  QuillController? _quillController;
  StreamSubscription<DocChange>? _docChangesSubscription;
  String _lastSavedNotesJson = defaultStepNotesJson;
  bool _hasUnsavedChanges = false;
  bool _isSaving = false;
  Future<bool>? _inFlightSave;
  bool _isImportingVideo = false;
  bool _isHandlingPop = false;
  int? _activeVideoId;

  @override
  void dispose() {
    _docChangesSubscription?.cancel();
    _quillController?.dispose();
    _editorFocusNode.dispose();
    _editorScrollController.dispose();
    super.dispose();
  }

  void _ensureEditorInitialized(DanceStep step) {
    if (_quillController != null) return;

    final document = _parseDocumentSafely(step.notesJson);
    final controller = QuillController(
      document: document,
      selection: const TextSelection.collapsed(offset: 0),
    );
    _lastSavedNotesJson = _serializeDocument(document);
    _quillController = controller;
    _docChangesSubscription = controller.document.changes.listen((_) {
      final currentJson = _serializeDocument(controller.document);
      final dirty = currentJson != _lastSavedNotesJson;
      if (dirty != _hasUnsavedChanges && mounted) {
        setState(() => _hasUnsavedChanges = dirty);
      }
    });
  }

  static Document _parseDocumentSafely(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List && decoded.isNotEmpty) {
        return Document.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to an empty document if stored JSON is malformed.
    }
    return Document();
  }

  static String _serializeDocument(Document document) =>
      jsonEncode(document.toDelta().toJson());

  Future<bool> _saveNotes({bool showFeedback = true}) {
    final inFlight = _inFlightSave;
    if (inFlight != null) {
      return inFlight;
    }

    final controller = _quillController;
    if (controller == null) return Future.value(true);

    final saveFuture = _performSaveNotes(
      controller: controller,
      showFeedback: showFeedback,
    );
    _inFlightSave = saveFuture;
    return saveFuture.whenComplete(() {
      if (identical(_inFlightSave, saveFuture)) {
        _inFlightSave = null;
      }
    });
  }

  Future<bool> _performSaveNotes({
    required QuillController controller,
    required bool showFeedback,
  }) async {
    final notesJson = _serializeDocument(controller.document);
    final notesPlainText = controller.document.toPlainText().trim();

    setState(() => _isSaving = true);
    try {
      await ref
          .read(stepsRepositoryProvider)
          .updateStep(
            id: widget.stepId,
            notesJson: notesJson,
            notesPlainText: notesPlainText,
          );
      if (!mounted) return true;
      setState(() {
        _lastSavedNotesJson = notesJson;
        _hasUnsavedChanges =
            _serializeDocument(controller.document) != _lastSavedNotesJson;
        _isSaving = false;
      });
      if (showFeedback) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notatki zapisane.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return true;
    } catch (error) {
      if (!mounted) return false;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się zapisać notatek: $error')),
      );
      return false;
    }
  }

  void _popSafely() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/steps');
    }
  }

  Future<void> _handlePopAttempt() async {
    if (_isHandlingPop) return;
    _isHandlingPop = true;
    try {
      final saved = await _saveNotes(showFeedback: false);
      if (!mounted) return;
      if (saved) {
        _popSafely();
        return;
      }

      final discard = await showConfirmDialog(
        context: context,
        title: 'Niezapisane zmiany',
        message:
            'Nie udało się zapisać zmian w notatkach. Czy chcesz opuścić ekran bez zapisywania?',
        confirmLabel: 'Wyjdź bez zapisu',
        cancelLabel: 'Zostań',
      );
      if (discard && mounted) {
        setState(() => _hasUnsavedChanges = false);
        _popSafely();
      }
    } finally {
      _isHandlingPop = false;
    }
  }

  Future<void> _showRenameDialog(DanceStep step) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameStepDialog(initialName: step.name),
    );

    if (newName == null || newName == step.name || !mounted) return;

    try {
      await ref
          .read(stepsRepositoryProvider)
          .updateStep(id: step.id, name: newName);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się zmienić nazwy: $error')),
      );
    }
  }

  Future<void> _importVideo() async {
    if (_isImportingVideo) return;
    setState(() => _isImportingVideo = true);

    String? copiedRelativePath;
    final storage = ref.read(videoStorageServiceProvider);

    try {
      final picked = await _imagePicker.pickVideo(source: ImageSource.gallery);
      if (picked == null) {
        return;
      }

      final imported = await storage.importVideo(
        picked.path,
        originalName: picked.name,
      );
      copiedRelativePath = imported.relativePath;

      final suggestedName = isGeneratedPickerVideoName(imported.originalName)
          ? defaultVideoDisplayName()
          : imported.originalName;
      String displayName = suggestedName;
      if (mounted) {
        final chosenName = await showVideoNameDialog(
          context: context,
          title: 'Nazwij nagranie',
          confirmLabel: 'Zapisz',
          cancelLabel: 'Domyślna',
          initialValue: suggestedName,
        );
        if (chosenName != null) {
          displayName = chosenName;
        }
      }

      final savedVideo = await ref
          .read(stepsRepositoryProvider)
          .addVideo(
            stepId: widget.stepId,
            relativePath: imported.relativePath,
            originalName: displayName,
            sizeBytes: imported.sizeBytes,
          );
      copiedRelativePath = null;

      if (!mounted) return;
      setState(() => _activeVideoId = savedVideo.id);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Dodano nagranie wideo.')));
    } on PlatformException catch (error) {
      await _cleanupFailedCopy(storage, copiedRelativePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nie udało się wybrać nagrania: ${error.message ?? error.code}',
          ),
        ),
      );
    } catch (error) {
      await _cleanupFailedCopy(storage, copiedRelativePath);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się dodać wideo: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isImportingVideo = false);
      }
    }
  }

  Future<void> _renameVideo(StepVideo video) async {
    final currentName = video.originalName?.trim().isNotEmpty == true
        ? video.originalName!.trim()
        : defaultVideoDisplayName();
    final newName = await showVideoNameDialog(
      context: context,
      title: 'Zmień nazwę nagrania',
      confirmLabel: 'Zapisz',
      initialValue: currentName,
    );
    if (newName == null || newName == currentName || !mounted) return;

    try {
      await ref
          .read(stepsRepositoryProvider)
          .renameVideo(videoId: video.id, name: newName);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się zmienić nazwy nagrania: $error')),
      );
    }
  }

  Future<void> _cleanupFailedCopy(
    VideoStorageService storage,
    String? relativePath,
  ) async {
    if (relativePath == null) return;
    try {
      await storage.deleteVideoFile(relativePath);
    } catch (_) {
      // Best-effort cleanup of an uncommitted video copy.
    }
  }

  Future<void> _confirmAndDeleteVideo(StepVideo video) async {
    final displayName = video.originalName?.trim().isNotEmpty == true
        ? video.originalName!.trim()
        : 'Nagranie wideo';

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Usuń nagranie',
      message:
          'Czy na pewno chcesz usunąć „$displayName”? Plik wideo zostanie trwale usunięty z aplikacji.',
      confirmLabel: 'Usuń',
    );
    if (!confirmed || !mounted) return;

    try {
      final relativePath = await ref
          .read(stepsRepositoryProvider)
          .deleteVideo(video.id);

      if (_activeVideoId == video.id && mounted) {
        setState(() => _activeVideoId = null);
      }

      if (relativePath != null) {
        _resolvedFileFutures.remove(relativePath);
        try {
          await ref
              .read(videoStorageServiceProvider)
              .deleteVideoFile(relativePath);
        } catch (_) {
          // Record is already deleted; orphan cleanup handles leftover files.
        }
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nagranie zostało usunięte.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nie udało się usunąć nagrania: $error')),
      );
    }
  }

  Future<File> _resolveFileFuture(String relativePath) {
    return _resolvedFileFutures.putIfAbsent(
      relativePath,
      () => ref.read(videoStorageServiceProvider).resolveFile(relativePath),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stepAsync = ref.watch(stepByIdProvider(widget.stepId));
    final videosAsync = ref.watch(stepVideosProvider(widget.stepId));
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hasUnsavedChanges) {
          _handlePopAttempt();
        }
      },
      child: stepAsync.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          appBar: AppBar(title: const Text('Krok')),
          body: EmptyState(
            icon: Icons.error_outline,
            title: 'Nie udało się wczytać kroku',
            message: '$error',
          ),
        ),
        data: (step) {
          if (step == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Krok')),
              body: const EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nie znaleziono kroku',
                message: 'Ten krok mógł zostać usunięty.',
              ),
            );
          }

          _ensureEditorInitialized(step);
          final quillController = _quillController!;
          final accentColor = step.category.accentColor;

          return Scaffold(
            appBar: AppBar(
              titleSpacing: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(step.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        step.danceStyle.displayName,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Zmień nazwę',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showRenameDialog(step),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton.tonalIcon(
                    onPressed: _isSaving ? null : () => _saveNotes(),
                    style: FilledButton.styleFrom(
                      backgroundColor: _hasUnsavedChanges
                          ? colorScheme.primaryContainer
                          : null,
                      foregroundColor: _hasUnsavedChanges
                          ? colorScheme.onPrimaryContainer
                          : null,
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _hasUnsavedChanges
                                ? Icons.save_rounded
                                : Icons.check_rounded,
                            size: 18,
                          ),
                    label: Text(_hasUnsavedChanges ? 'Zapisz*' : 'Zapisz'),
                  ),
                ),
              ],
            ),
            body: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                _buildNotesSection(context, quillController),
                const SizedBox(height: 24),
                _buildVideosSection(context, videosAsync),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotesSection(BuildContext context, QuillController controller) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Icon(Icons.notes_rounded, size: 20, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Notatki',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (_hasUnsavedChanges)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Niezapisane zmiany',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.6),
              border: Border.symmetric(
                horizontal: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: QuillSimpleToolbar(
              controller: controller,
              config: const QuillSimpleToolbarConfig(
                multiRowsDisplay: false,
                showUndo: true,
                showRedo: true,
                showBoldButton: true,
                showItalicButton: true,
                showUnderLineButton: true,
                showStrikeThrough: true,
                showFontSize: true,
                showHeaderStyle: true,
                showColorButton: true,
                showBackgroundColorButton: true,
                showClearFormat: true,
                showAlignmentButtons: true,
                showListBullets: true,
                showListNumbers: true,
                showQuote: true,
                showLink: true,
                showFontFamily: false,
                showSmallButton: false,
                showInlineCode: false,
                showCodeBlock: false,
                showListCheck: false,
                showSubscript: false,
                showSuperscript: false,
                showDirection: false,
                showSearchButton: false,
                showIndent: false,
                showClipboardCut: false,
                showClipboardCopy: false,
                showClipboardPaste: false,
                showLineHeightButton: false,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 280),
            child: Container(
              color: colorScheme.surfaceContainerLowest,
              child: QuillEditor(
                controller: controller,
                focusNode: _editorFocusNode,
                scrollController: _editorScrollController,
                config: QuillEditorConfig(
                  scrollable: false,
                  expands: false,
                  autoFocus: false,
                  padding: const EdgeInsets.all(16),
                  placeholder:
                      'Dodaj opis kroku, liczenie, wskazówki techniczne...',
                  customStyles: _buildDarkEditorStyles(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  DefaultStyles _buildDarkEditorStyles(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseBody = TextStyle(
      fontFamily: 'Lato',
      fontSize: 16,
      height: 1.45,
      color: colorScheme.onSurface,
    );

    return DefaultStyles(
      paragraph: DefaultTextBlockStyle(
        baseBody,
        HorizontalSpacing.zero,
        const VerticalSpacing(4, 4),
        VerticalSpacing.zero,
        null,
      ),
      placeHolder: DefaultTextBlockStyle(
        baseBody.copyWith(color: colorScheme.onSurfaceVariant),
        HorizontalSpacing.zero,
        VerticalSpacing.zero,
        VerticalSpacing.zero,
        null,
      ),
      h1: DefaultTextBlockStyle(
        baseBody.copyWith(fontSize: 26, fontWeight: FontWeight.bold),
        HorizontalSpacing.zero,
        const VerticalSpacing(12, 6),
        VerticalSpacing.zero,
        null,
      ),
      h2: DefaultTextBlockStyle(
        baseBody.copyWith(fontSize: 22, fontWeight: FontWeight.bold),
        HorizontalSpacing.zero,
        const VerticalSpacing(10, 4),
        VerticalSpacing.zero,
        null,
      ),
      h3: DefaultTextBlockStyle(
        baseBody.copyWith(fontSize: 19, fontWeight: FontWeight.w700),
        HorizontalSpacing.zero,
        const VerticalSpacing(8, 4),
        VerticalSpacing.zero,
        null,
      ),
      quote: DefaultTextBlockStyle(
        baseBody.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
        const HorizontalSpacing(12, 0),
        const VerticalSpacing(6, 6),
        VerticalSpacing.zero,
        BoxDecoration(
          border: Border(
            left: BorderSide(color: colorScheme.primary, width: 3),
          ),
        ),
      ),
    );
  }

  Widget _buildVideosSection(
    BuildContext context,
    AsyncValue<List<StepVideo>> videosAsync,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final count = videosAsync.valueOrNull?.length ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.video_library_outlined,
              size: 20,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Nagrania wideo ($count)',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: _isImportingVideo ? null : _importVideo,
              icon: _isImportingVideo
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.video_call_outlined, size: 20),
              label: const Text('Dodaj wideo'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        videosAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Nie udało się wczytać nagrań: $error',
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
              ),
            ),
          ),
          data: (videos) {
            if (videos.isEmpty) {
              return Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 28,
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.movie_outlined,
                        size: 40,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Brak nagrań wideo',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dodaj nagranie z galerii, aby ćwiczyć krok w zwolnionym tempie.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < videos.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _buildVideoCard(context, videos[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildVideoCard(BuildContext context, StepVideo video) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isActive = _activeVideoId == video.id;
    final displayName = video.originalName?.trim().isNotEmpty == true
        ? video.originalName!.trim()
        : 'Nagranie wideo';
    final metaParts = <String>[
      _formatDate(video.createdAt),
      if (video.sizeBytes != null) _formatBytes(video.sizeBytes!),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: isActive ? 'Zamknij odtwarzacz' : 'Odtwórz wideo',
                  onPressed: () {
                    setState(() {
                      _activeVideoId = isActive ? null : video.id;
                    });
                  },
                  icon: Icon(
                    isActive ? Icons.close_rounded : Icons.play_arrow_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        metaParts.join(' • '),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Zmień nazwę nagrania',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _renameVideo(video),
                ),
                IconButton(
                  tooltip: 'Usuń wideo',
                  icon: Icon(Icons.delete_outline, color: colorScheme.error),
                  onPressed: () => _confirmAndDeleteVideo(video),
                ),
              ],
            ),
            if (isActive) ...[
              const SizedBox(height: 12),
              FutureBuilder<File>(
                future: _resolveFileFuture(video.relativePath),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.45,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Nie znaleziono pliku wideo na urządzeniu',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return StepVideoPlayer(
                    key: ValueKey('video_player_${video.id}'),
                    file: snapshot.data!,
                    autoPlay: true,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _formatDate(int epochMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day.$month.${dt.year}, $hour:$minute';
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

class _RenameStepDialog extends StatefulWidget {
  const _RenameStepDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameStepDialog> createState() => _RenameStepDialogState();
}

class _RenameStepDialogState extends State<_RenameStepDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName,
  );
  String? _validationError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _validationError = 'Podaj nazwę kroku.');
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Zmień nazwę kroku'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: 'Nazwa kroku',
          errorText: _validationError,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Zapisz')),
      ],
    );
  }
}
