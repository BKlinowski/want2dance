import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/core/widgets/video_name_dialog.dart';
import 'package:want2dance/features/choreo/state/choreo_providers.dart';
import 'package:want2dance/features/steps/presentation/widgets/step_video_player.dart';

class ChoreoNotesAndVideosTab extends ConsumerStatefulWidget {
  const ChoreoNotesAndVideosTab({
    super.key,
    required this.choreography,
    required this.onDirtyChanged,
  });

  final Choreography choreography;
  final ValueChanged<bool> onDirtyChanged;

  @override
  ConsumerState<ChoreoNotesAndVideosTab> createState() =>
      ChoreoNotesAndVideosTabState();
}

class ChoreoNotesAndVideosTabState
    extends ConsumerState<ChoreoNotesAndVideosTab>
    with AutomaticKeepAliveClientMixin {
  final FocusNode _editorFocusNode = FocusNode();
  final ScrollController _editorScrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();

  QuillController? _quillController;
  StreamSubscription<DocChange>? _docChangesSubscription;
  String _lastSavedNotesJson = '';
  bool _hasUnsavedChanges = false;
  bool _isSaving = false;
  bool _isImportingVideo = false;
  Future<bool>? _inFlightSave;
  int? _activeVideoId;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initEditor(widget.choreography.notesJson);
  }

  @override
  void didUpdateWidget(covariant ChoreoNotesAndVideosTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.choreography.id != widget.choreography.id) {
      _docChangesSubscription?.cancel();
      _quillController?.dispose();
      _initEditor(widget.choreography.notesJson);
    }
  }

  @override
  void dispose() {
    _docChangesSubscription?.cancel();
    _quillController?.dispose();
    _editorFocusNode.dispose();
    _editorScrollController.dispose();
    super.dispose();
  }

  void _initEditor(String rawNotesJson) {
    final document = _decodeDocument(rawNotesJson);
    _lastSavedNotesJson = _encodeDocumentJson(document);
    final controller = QuillController(
      document: document,
      selection: const TextSelection.collapsed(offset: 0),
    );
    _quillController = controller;
    _docChangesSubscription = controller.document.changes.listen((event) {
      if (event.source == ChangeSource.local) {
        final currentJson = _encodeDocumentJson(controller.document);
        final dirty = currentJson != _lastSavedNotesJson;
        if (dirty != _hasUnsavedChanges && mounted) {
          setState(() => _hasUnsavedChanges = dirty);
          widget.onDirtyChanged(dirty);
        }
      }
    });
  }

  Document _decodeDocument(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        return Document.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to empty document when persisted JSON is malformed.
    }
    return Document();
  }

  String _encodeDocumentJson(Document document) =>
      jsonEncode(document.toDelta().toJson());

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> saveNotes({bool showFeedback = true}) async {
    final inFlight = _inFlightSave;
    if (inFlight != null) {
      return inFlight;
    }

    final controller = _quillController;
    if (controller == null) return true;

    final currentJson = _encodeDocumentJson(controller.document);
    if (currentJson == _lastSavedNotesJson) {
      return true;
    }

    final future = _performSave(controller, showFeedback: showFeedback);
    _inFlightSave = future;
    try {
      return await future;
    } finally {
      _inFlightSave = null;
    }
  }

  Future<bool> _performSave(
    QuillController controller, {
    required bool showFeedback,
  }) async {
    if (mounted) setState(() => _isSaving = true);
    final notesJson = _encodeDocumentJson(controller.document);
    final notesPlainText = controller.document.toPlainText().trim();

    try {
      await ref
          .read(choreoRepositoryProvider)
          .updateChoreographyNotes(
            id: widget.choreography.id,
            notesJson: notesJson,
            notesPlainText: notesPlainText,
          );
      _lastSavedNotesJson = notesJson;
      final latestJson = _encodeDocumentJson(controller.document);
      final stillDirty = latestJson != _lastSavedNotesJson;
      if (mounted) {
        setState(() => _hasUnsavedChanges = stillDirty);
        widget.onDirtyChanged(stillDirty);
      }
      if (showFeedback) {
        _showSnackBar('Notatki choreografii zapisane.');
      }
      return true;
    } catch (_) {
      _showSnackBar('Nie udało się zapisać notatek.');
      return false;
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _importVideo() async {
    if (_isImportingVideo) return;

    XFile? picked;
    try {
      picked = await _imagePicker.pickVideo(source: ImageSource.gallery);
    } catch (_) {
      _showSnackBar('Nie udało się otworzyć galerii.');
      return;
    }
    if (picked == null || !mounted) return;

    setState(() => _isImportingVideo = true);
    final videoStorage = ref.read(videoStorageServiceProvider);
    String? importedPath;
    try {
      final imported = await videoStorage.importVideo(picked.path);
      importedPath = imported.relativePath;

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

      await ref
          .read(choreoRepositoryProvider)
          .addVideo(
            choreographyId: widget.choreography.id,
            relativePath: imported.relativePath,
            originalName: displayName,
            sizeBytes: imported.sizeBytes,
          );
      _showSnackBar('Dodano nagranie choreografii.');
    } catch (_) {
      if (importedPath != null) {
        await videoStorage.deleteVideoFile(importedPath);
      }
      _showSnackBar('Nie udało się dodać nagrania wideo.');
    } finally {
      if (mounted) setState(() => _isImportingVideo = false);
    }
  }

  Future<void> _renameVideo(ChoreographyVideo video) async {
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
          .read(choreoRepositoryProvider)
          .renameVideo(videoId: video.id, name: newName);
    } catch (_) {
      _showSnackBar('Nie udało się zmienić nazwy nagrania.');
    }
  }

  Future<void> _deleteVideo(ChoreographyVideo video) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Usunąć nagranie?',
      message:
          'Nagranie „${video.originalName ?? 'Nagranie wideo'}” zostanie '
          'trwale usunięte z tej choreografii.',
      confirmLabel: 'Usuń',
    );
    if (!confirmed || !mounted) return;

    try {
      if (_activeVideoId == video.id) {
        setState(() => _activeVideoId = null);
      }
      final relativePath = await ref
          .read(choreoRepositoryProvider)
          .deleteVideo(video.id);
      if (relativePath != null) {
        await ref
            .read(videoStorageServiceProvider)
            .deleteVideoFile(relativePath);
      }
      _showSnackBar('Usunięto nagranie.');
    } catch (_) {
      _showSnackBar('Nie udało się usunąć nagrania.');
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = _quillController!;
    final videosAsync = ref.watch(
      choreographyVideosProvider(widget.choreography.id),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.notes_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Notatki',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      onPressed: _isSaving ? null : () => saveNotes(),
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
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh.withValues(
                    alpha: 0.6,
                  ),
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
                constraints: const BoxConstraints(minHeight: 240),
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
                          'Dodaj notatki do całej choreografii (muzyka, wejście, '
                          'przejścia, charakter)...',
                      customStyles: _buildDarkEditorStyles(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildVideosSection(context, videosAsync),
      ],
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
    AsyncValue<List<ChoreographyVideo>> videosAsync,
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
                'Nagrania choreografii ($count)',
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
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(
                        Icons.videocam_off_outlined,
                        size: 36,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Brak nagrań wideo dla tej choreografii.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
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
                for (final video in videos) ...[
                  _ChoreoVideoCard(
                    video: video,
                    isExpanded: _activeVideoId == video.id,
                    onTogglePlay: () {
                      setState(() {
                        _activeVideoId = _activeVideoId == video.id
                            ? null
                            : video.id;
                      });
                    },
                    onRename: () => _renameVideo(video),
                    onDelete: () => _deleteVideo(video),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ChoreoVideoCard extends ConsumerWidget {
  const _ChoreoVideoCard({
    required this.video,
    required this.isExpanded,
    required this.onTogglePlay,
    required this.onRename,
    required this.onDelete,
  });

  final ChoreographyVideo video;
  final bool isExpanded;
  final VoidCallback onTogglePlay;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final title = video.originalName?.trim().isNotEmpty == true
        ? video.originalName!.trim()
        : 'Nagranie choreografii';
    final created = DateTime.fromMillisecondsSinceEpoch(video.createdAt);
    final dateText =
        '${created.day.toString().padLeft(2, '0')}.'
        '${created.month.toString().padLeft(2, '0')}.'
        '${created.year}';
    final sizeText = _formatFileSize(video.sizeBytes);
    final subtitle = sizeText == null ? dateText : '$dateText · $sizeText';

    return Card(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              isExpanded
                  ? Icons.pause_circle_outline_rounded
                  : Icons.play_circle_outline_rounded,
              color: colorScheme.primary,
              size: 32,
            ),
            title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Zmień nazwę nagrania',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onRename,
                ),
                IconButton(
                  tooltip: 'Usuń nagranie',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colorScheme.error,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            onTap: onTogglePlay,
          ),
          if (isExpanded)
            FutureBuilder<File>(
              future: ref
                  .read(videoStorageServiceProvider)
                  .resolveFile(video.relativePath),
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                final file = snapshot.data;
                if (file == null) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Nie udało się odczytać pliku wideo.'),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: StepVideoPlayer(
                    key: ValueKey(video.id),
                    file: file,
                    autoPlay: true,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  static String? _formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return null;
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
