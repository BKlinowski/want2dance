import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/core/widgets/confirm_dialog.dart';
import 'package:want2dance/features/backup/data/backup_service.dart';

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _includeVideos = false;
  bool _isBusy = false;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _exportBackup() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);

    try {
      final tempDir = await getTemporaryDirectory();
      final backupFile = await ref
          .read(backupServiceProvider)
          .exportBackupZip(
            outputDirectory: tempDir,
            includeVideos: _includeVideos,
          );

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(backupFile.path)],
          subject: 'Kopia zapasowa want2dance',
        ),
      );

      _showMessage(
        _includeVideos
            ? 'Przygotowano pełną kopię zapasową (z nagraniami wideo).'
            : 'Przygotowano lekką kopię zapasową (bez nagrań wideo).',
      );
    } catch (error) {
      _showMessage('Nie udało się utworzyć kopii zapasowej: $error');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _restoreBackup() async {
    if (_isBusy) return;

    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    final path = picked?.files.single.path;
    if (path == null || !mounted) return;

    setState(() => _isBusy = true);
    try {
      final backupFile = File(path);
      final service = ref.read(backupServiceProvider);
      final preview = await service.inspectBackupZip(backupFile);

      if (!mounted) return;
      final confirmed = await showConfirmDialog(
        context: context,
        title: 'Przywrócić kopię zapasową?',
        message:
            'Obecne dane w aplikacji (choreografie, kroki, notatki, KTT'
            '${preview.includesVideos ? ' i wideo' : ''}) zostaną zastąpione '
            'zawartością wybranego pliku.',
        confirmLabel: 'Przywróć',
        details: _buildPreviewDetails(preview),
      );

      if (!confirmed || !mounted) return;

      final result = await service.restoreBackupZip(backupFile);
      _showMessage(_formatRestoreSummary(result));
    } on FormatException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Nie udało się przywrócić kopii zapasowej: $error');
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  List<String> _buildPreviewDetails(BackupPreview preview) {
    final details = <String>[
      if (preview.createdAt != null)
        'Data kopii: ${_formatDate(preview.createdAt!)}',
      'Kroki: ${preview.stepCount}',
      'Choreografie: ${preview.choreographyCount}',
      'Miesiące KTT: ${preview.kttMonthCount}',
    ];

    if (preview.includesVideos) {
      details.add('Nagrania wideo: ${preview.videoCount}');
      if (preview.missingVideoFiles > 0) {
        details.add(
          'Brakujące pliki wideo (zostaną pominięte): '
          '${preview.missingVideoFiles}',
        );
      }
    } else {
      details.add('Bez plików wideo (stare załączniki zostaną usunięte)');
    }

    return details;
  }

  String _formatRestoreSummary(BackupRestoreResult result) {
    final base =
        'Przywrócono: ${result.stepCount} kroków, '
        '${result.choreographyCount} choreografii, '
        '${result.kttMonthCount} mies. KTT';
    if (result.restoredVideoCount > 0) {
      return '$base, ${result.restoredVideoCount} nagrań wideo.';
    }
    return '$base.';
  }

  static String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final y = date.year.toString().padLeft(4, '0');
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '$d.$m.$y, $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kopia zapasowa')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.upload_file_rounded,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Utwórz kopię zapasową',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Eksportuje wszystkie choreografie, kroki, notatki '
                        'oraz historię KTT do jednego pliku .zip. Możesz '
                        'zapisać go w Plikach, iCloud Drive lub na Dysku Google.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Dołącz nagrania wideo'),
                        subtitle: Text(
                          _includeVideos
                              ? 'Pełna kopia — plik może być duży.'
                              : 'Lekka kopia — szybki eksport bez filmów.',
                        ),
                        value: _includeVideos,
                        onChanged: _isBusy
                            ? null
                            : (value) => setState(() => _includeVideos = value),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isBusy ? null : _exportBackup,
                          icon: const Icon(Icons.archive_rounded),
                          label: const Text('Eksportuj kopię (.zip)'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.restore_rounded,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Przywróć z kopii',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Wybierz wcześniej zapisany plik .zip. Przed '
                        'zastąpieniem danych zobaczysz podsumowanie zawartości '
                        'kopii. Jeśli kopia nie zawiera wideo, puste '
                        'załączniki zostaną pominięte.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isBusy ? null : _restoreBackup,
                          icon: const Icon(Icons.folder_open_rounded),
                          label: const Text('Wybierz plik kopii (.zip)'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (_isBusy)
            Container(
              color: Colors.black.withValues(alpha: 0.35),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
