import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/media/video_storage_service.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/features/ktt/data/ktt_repository.dart';

class BackupPreview {
  const BackupPreview({
    required this.createdAt,
    required this.includesVideos,
    required this.stepCount,
    required this.choreographyCount,
    required this.kttMonthCount,
    required this.videoCount,
    required this.missingVideoFiles,
  });

  final DateTime? createdAt;
  final bool includesVideos;
  final int stepCount;
  final int choreographyCount;
  final int kttMonthCount;
  final int videoCount;
  final int missingVideoFiles;
}

class BackupRestoreResult {
  const BackupRestoreResult({
    required this.stepCount,
    required this.choreographyCount,
    required this.kttMonthCount,
    required this.restoredVideoCount,
    required this.skippedVideoCount,
  });

  final int stepCount;
  final int choreographyCount;
  final int kttMonthCount;
  final int restoredVideoCount;
  final int skippedVideoCount;
}

class _ParsedBackup {
  const _ParsedBackup({
    required this.createdAt,
    required this.includesVideos,
    required this.danceSteps,
    required this.stepVideos,
    required this.choreographies,
    required this.choreographyVideos,
    required this.choreographySteps,
    required this.kttMonths,
    required this.appSettings,
    required this.archiveVideoEntries,
  });

  final DateTime? createdAt;
  final bool includesVideos;
  final List<DanceStep> danceSteps;
  final List<StepVideo> stepVideos;
  final List<Choreography> choreographies;
  final List<ChoreographyVideo> choreographyVideos;
  final List<ChoreographyStep> choreographySteps;
  final List<KttMonth> kttMonths;
  final List<AppSetting> appSettings;
  final Map<String, ArchiveFile> archiveVideoEntries;
}

class BackupService {
  BackupService(this._db, this._videoStorage);

  static const int formatVersion = 2;
  static const String appIdentifier = 'want2dance';
  static const String manifestFileName = 'backup.json';
  static const String _seedFlagKey = 'initial_steps_seeded_v1';

  final AppDatabase _db;
  final VideoStorageService _videoStorage;

  Future<File> exportBackupZip({
    required Directory outputDirectory,
    required bool includeVideos,
  }) async {
    final snapshot = await _db.transaction(() async {
      final danceSteps = await _db.select(_db.danceSteps).get();
      final stepVideos = await _db.select(_db.stepVideos).get();
      final choreographies = await _db.select(_db.choreographies).get();
      final choreographyVideos = await _db.select(_db.choreographyVideos).get();
      final choreographySteps = await _db.select(_db.choreographySteps).get();
      final kttMonths = await _db.select(_db.kttMonths).get();
      final appSettings = await _db.select(_db.appSettings).get();
      return (
        danceSteps: danceSteps,
        stepVideos: stepVideos,
        choreographies: choreographies,
        choreographyVideos: choreographyVideos,
        choreographySteps: choreographySteps,
        kttMonths: kttMonths,
        appSettings: appSettings,
      );
    });

    final now = DateTime.now();
    final manifest = <String, dynamic>{
      'formatVersion': formatVersion,
      'app': appIdentifier,
      'createdAt': now.toIso8601String(),
      'includesVideos': includeVideos,
      'data': <String, dynamic>{
        'danceSteps': snapshot.danceSteps
            .map(
              (s) => {
                'id': s.id,
                'name': s.name,
                'category': s.category.name,
                'danceStyle': s.danceStyle.name,
                'notesJson': s.notesJson,
                'notesPlainText': s.notesPlainText,
                'iconKey': s.iconKey,
                'isSeeded': s.isSeeded,
                'createdAt': s.createdAt,
                'updatedAt': s.updatedAt,
              },
            )
            .toList(),
        'stepVideos': includeVideos
            ? snapshot.stepVideos
                  .map(
                    (v) => {
                      'id': v.id,
                      'stepId': v.stepId,
                      'relativePath': v.relativePath,
                      'originalName': v.originalName,
                      'durationMs': v.durationMs,
                      'sizeBytes': v.sizeBytes,
                      'createdAt': v.createdAt,
                    },
                  )
                  .toList()
            : <Map<String, dynamic>>[],
        'choreographies': snapshot.choreographies
            .map(
              (c) => {
                'id': c.id,
                'name': c.name,
                'category': c.category.name,
                'danceStyle': c.danceStyle.name,
                'sortOrder': c.sortOrder,
                'notesJson': c.notesJson,
                'notesPlainText': c.notesPlainText,
                'createdAt': c.createdAt,
                'updatedAt': c.updatedAt,
              },
            )
            .toList(),
        'choreographyVideos': includeVideos
            ? snapshot.choreographyVideos
                  .map(
                    (v) => {
                      'id': v.id,
                      'choreographyId': v.choreographyId,
                      'relativePath': v.relativePath,
                      'originalName': v.originalName,
                      'durationMs': v.durationMs,
                      'sizeBytes': v.sizeBytes,
                      'createdAt': v.createdAt,
                    },
                  )
                  .toList()
            : <Map<String, dynamic>>[],
        'choreographySteps': snapshot.choreographySteps
            .map(
              (cs) => {
                'id': cs.id,
                'choreographyId': cs.choreographyId,
                'stepId': cs.stepId,
                'position': cs.position,
              },
            )
            .toList(),
        'kttMonths': snapshot.kttMonths
            .map(
              (m) => {
                'id': m.id,
                'yearMonth': m.yearMonth,
                'basePricePln': m.basePricePln,
                'checkIns': m.checkIns,
                'isPaid': m.isPaid,
                'paidAt': m.paidAt,
                'updatedAt': m.updatedAt,
              },
            )
            .toList(),
        'appSettings': snapshot.appSettings
            .map((a) => {'key': a.key, 'value': a.value})
            .toList(),
      },
    };

    final archive = Archive();
    final manifestBytes = utf8.encode(jsonEncode(manifest));
    archive.addFile(
      ArchiveFile(manifestFileName, manifestBytes.length, manifestBytes),
    );

    if (includeVideos) {
      final allPaths = <String>{
        ...snapshot.stepVideos.map((v) => v.relativePath),
        ...snapshot.choreographyVideos.map((v) => v.relativePath),
      };
      for (final rawPath in allPaths) {
        final safePath = _normalizeSafeVideoPath(rawPath);
        if (safePath == null) continue;

        final file = await _videoStorage.resolveFile(safePath);
        if (await file.exists()) {
          final bytes = await file.readAsBytes();
          archive.addFile(ArchiveFile(safePath, bytes.length, bytes));
        }
      }
    }

    final encoded = ZipEncoder().encode(archive);
    if (!await outputDirectory.exists()) {
      await outputDirectory.create(recursive: true);
    }

    final dateTag =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final outputFile = File(
      p.join(outputDirectory.path, 'want2dance-backup-$dateTag.zip'),
    );
    await outputFile.writeAsBytes(encoded, flush: true);
    return outputFile;
  }

  Future<BackupPreview> inspectBackupZip(File zipFile) async {
    final parsed = await _readAndValidateZip(zipFile);
    var availableVideos = 0;
    var missingVideos = 0;

    if (parsed.includesVideos) {
      for (final video in parsed.stepVideos) {
        if (parsed.archiveVideoEntries.containsKey(video.relativePath)) {
          availableVideos++;
        } else {
          missingVideos++;
        }
      }
      for (final video in parsed.choreographyVideos) {
        if (parsed.archiveVideoEntries.containsKey(video.relativePath)) {
          availableVideos++;
        } else {
          missingVideos++;
        }
      }
    }

    return BackupPreview(
      createdAt: parsed.createdAt,
      includesVideos: parsed.includesVideos,
      stepCount: parsed.danceSteps.length,
      choreographyCount: parsed.choreographies.length,
      kttMonthCount: parsed.kttMonths.length,
      videoCount: availableVideos,
      missingVideoFiles: missingVideos,
    );
  }

  Future<BackupRestoreResult> restoreBackupZip(File zipFile) async {
    final parsed = await _readAndValidateZip(zipFile);

    final videosToInsert = <StepVideo>[];
    final choreoVideosToInsert = <ChoreographyVideo>[];
    final validRelativePaths = <String>{};
    var skippedVideoCount = 0;

    if (parsed.includesVideos) {
      for (final video in parsed.stepVideos) {
        final entry = parsed.archiveVideoEntries[video.relativePath];
        if (entry == null) {
          skippedVideoCount++;
          continue;
        }

        final targetFile = await _videoStorage.resolveFile(video.relativePath);
        if (!await targetFile.parent.exists()) {
          await targetFile.parent.create(recursive: true);
        }
        await targetFile.writeAsBytes(entry.content as List<int>, flush: true);

        videosToInsert.add(video);
        validRelativePaths.add(video.relativePath);
      }
      for (final video in parsed.choreographyVideos) {
        final entry = parsed.archiveVideoEntries[video.relativePath];
        if (entry == null) {
          skippedVideoCount++;
          continue;
        }

        final targetFile = await _videoStorage.resolveFile(video.relativePath);
        if (!await targetFile.parent.exists()) {
          await targetFile.parent.create(recursive: true);
        }
        await targetFile.writeAsBytes(entry.content as List<int>, flush: true);

        choreoVideosToInsert.add(video);
        validRelativePaths.add(video.relativePath);
      }
    }

    await _db.transaction(() async {
      await _db.delete(_db.choreographySteps).go();
      await _db.delete(_db.choreographyVideos).go();
      await _db.delete(_db.stepVideos).go();
      await _db.delete(_db.choreographies).go();
      await _db.delete(_db.danceSteps).go();
      await _db.delete(_db.kttMonths).go();
      await _db.delete(_db.appSettings).go();

      await _db.batch((batch) {
        if (parsed.danceSteps.isNotEmpty) {
          batch.insertAll(_db.danceSteps, parsed.danceSteps);
        }
        if (videosToInsert.isNotEmpty) {
          batch.insertAll(_db.stepVideos, videosToInsert);
        }
        if (parsed.choreographies.isNotEmpty) {
          batch.insertAll(_db.choreographies, parsed.choreographies);
        }
        if (choreoVideosToInsert.isNotEmpty) {
          batch.insertAll(_db.choreographyVideos, choreoVideosToInsert);
        }
        if (parsed.choreographySteps.isNotEmpty) {
          batch.insertAll(_db.choreographySteps, parsed.choreographySteps);
        }
        if (parsed.kttMonths.isNotEmpty) {
          batch.insertAll(_db.kttMonths, parsed.kttMonths);
        }
        if (parsed.appSettings.isNotEmpty) {
          batch.insertAll(_db.appSettings, parsed.appSettings);
        }
      });

      // Keep the seed flag set so deleted seeded steps are never re-inserted.
      await _db
          .into(_db.appSettings)
          .insertOnConflictUpdate(
            AppSettingsCompanion.insert(key: _seedFlagKey, value: 'true'),
          );
    });

    await _videoStorage.cleanupOrphanFiles(validRelativePaths);

    return BackupRestoreResult(
      stepCount: parsed.danceSteps.length,
      choreographyCount: parsed.choreographies.length,
      kttMonthCount: parsed.kttMonths.length,
      restoredVideoCount: videosToInsert.length + choreoVideosToInsert.length,
      skippedVideoCount: skippedVideoCount,
    );
  }

  Future<_ParsedBackup> _readAndValidateZip(File zipFile) async {
    if (!await zipFile.exists()) {
      throw const FormatException('Wybrany plik kopii zapasowej nie istnieje.');
    }

    final Archive archive;
    try {
      final bytes = await zipFile.readAsBytes();
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException(
        'Nie udało się odczytać archiwum ZIP. Plik może być uszkodzony.',
      );
    }

    ArchiveFile? manifestFile;
    final archiveVideoEntries = <String, ArchiveFile>{};

    for (final file in archive.files) {
      if (!file.isFile) continue;
      final normalized = file.name.replaceAll('\\', '/');
      if (normalized == manifestFileName) {
        manifestFile = file;
        continue;
      }

      final safeVideoPath = _normalizeSafeVideoPath(normalized);
      if (safeVideoPath != null) {
        archiveVideoEntries[safeVideoPath] = file;
      }
    }

    if (manifestFile == null) {
      throw const FormatException(
        'Archiwum nie zawiera pliku backup.json aplikacji want2dance.',
      );
    }

    final Map<String, dynamic> root;
    try {
      final decoded = jsonDecode(
        utf8.decode(manifestFile.content as List<int>),
      );
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Nieprawidłowa struktura backup.json.');
      }
      root = decoded;
    } catch (_) {
      throw const FormatException(
        'Nie udało się odczytać danych z pliku backup.json.',
      );
    }

    if (root['app'] != appIdentifier) {
      throw const FormatException(
        'Ten plik nie jest kopią aplikacji want2dance.',
      );
    }
    final version = root['formatVersion'];
    if (version is! int || version > formatVersion || version < 1) {
      throw const FormatException(
        'Nieobsługiwana wersja formatu kopii zapasowej.',
      );
    }

    final createdAtRaw = root['createdAt'];
    final createdAt = createdAtRaw is String
        ? DateTime.tryParse(createdAtRaw)
        : null;
    final includesVideos = root['includesVideos'] == true;

    final data = root['data'];
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Brak sekcji danych w pliku backup.json.');
    }

    final danceSteps = _parseDanceSteps(data['danceSteps']);
    final stepIds = danceSteps.map((s) => s.id).toSet();

    final choreographies = _parseChoreographies(data['choreographies']);
    final choreoIds = choreographies.map((c) => c.id).toSet();

    final choreographySteps = _parseChoreographySteps(
      data['choreographySteps'],
      validChoreoIds: choreoIds,
      validStepIds: stepIds,
    );

    final stepVideos = includesVideos
        ? _parseStepVideos(data['stepVideos'], validStepIds: stepIds)
        : <StepVideo>[];
    final choreographyVideos = includesVideos
        ? _parseChoreographyVideos(
            data['choreographyVideos'],
            validChoreoIds: choreoIds,
          )
        : <ChoreographyVideo>[];

    final kttMonths = _parseKttMonths(data['kttMonths']);
    final appSettings = _parseAppSettings(data['appSettings']);

    return _ParsedBackup(
      createdAt: createdAt,
      includesVideos: includesVideos,
      danceSteps: danceSteps,
      stepVideos: stepVideos,
      choreographies: choreographies,
      choreographyVideos: choreographyVideos,
      choreographySteps: choreographySteps,
      kttMonths: kttMonths,
      appSettings: appSettings,
      archiveVideoEntries: archiveVideoEntries,
    );
  }

  List<DanceStep> _parseDanceSteps(dynamic raw) {
    final list = _requireList(raw, 'danceSteps');
    final seenIds = <int>{};
    return list.map((item) {
      final map = _requireMap(item, 'danceSteps');
      final id = _requireInt(map, 'id');
      if (!seenIds.add(id)) {
        throw FormatException('Duplikat ID kroku: $id.');
      }
      final style = DanceStyle.tryParse(map['danceStyle'] as String?);
      if (style == null) {
        throw FormatException('Nieznany taniec w kroku #$id.');
      }
      final category =
          DanceCategory.tryParse(map['category'] as String?) ??
          style.danceCategory;
      final name = _requireString(map, 'name').trim();
      if (name.isEmpty) {
        throw FormatException('Krok #$id ma pustą nazwę.');
      }
      return DanceStep(
        id: id,
        name: name,
        category: category,
        danceStyle: style,
        notesJson: map['notesJson'] as String? ?? '[{"insert":"\\n"}]',
        notesPlainText: map['notesPlainText'] as String? ?? '',
        iconKey: map['iconKey'] as String?,
        isSeeded: map['isSeeded'] == true,
        createdAt: _requireInt(map, 'createdAt'),
        updatedAt: _requireInt(map, 'updatedAt'),
      );
    }).toList();
  }

  List<Choreography> _parseChoreographies(dynamic raw) {
    final list = _requireList(raw, 'choreographies');
    final seenIds = <int>{};
    return list.map((item) {
      final map = _requireMap(item, 'choreographies');
      final id = _requireInt(map, 'id');
      if (!seenIds.add(id)) {
        throw FormatException('Duplikat ID choreografii: $id.');
      }
      final style = DanceStyle.tryParse(map['danceStyle'] as String?);
      if (style == null) {
        throw FormatException('Nieznany taniec w choreografii #$id.');
      }
      final category =
          DanceCategory.tryParse(map['category'] as String?) ??
          style.danceCategory;
      final name = _requireString(map, 'name').trim();
      if (name.isEmpty) {
        throw FormatException('Choreografia #$id ma pustą nazwę.');
      }
      return Choreography(
        id: id,
        name: name,
        category: category,
        danceStyle: style,
        sortOrder: map['sortOrder'] is int ? map['sortOrder'] as int : 0,
        notesJson: map['notesJson'] as String? ?? '[{"insert":"\\n"}]',
        notesPlainText: map['notesPlainText'] as String? ?? '',
        createdAt: _requireInt(map, 'createdAt'),
        updatedAt: _requireInt(map, 'updatedAt'),
      );
    }).toList();
  }

  List<ChoreographyStep> _parseChoreographySteps(
    dynamic raw, {
    required Set<int> validChoreoIds,
    required Set<int> validStepIds,
  }) {
    final list = _requireList(raw, 'choreographySteps');
    final seenIds = <int>{};
    return list.map((item) {
      final map = _requireMap(item, 'choreographySteps');
      final id = _requireInt(map, 'id');
      if (!seenIds.add(id)) {
        throw FormatException('Duplikat ID wpisu choreografii: $id.');
      }
      final choreoId = _requireInt(map, 'choreographyId');
      final stepId = _requireInt(map, 'stepId');
      if (!validChoreoIds.contains(choreoId) ||
          !validStepIds.contains(stepId)) {
        throw const FormatException(
          'Niespójne powiązania między choreografiami a krokami w kopii.',
        );
      }
      return ChoreographyStep(
        id: id,
        choreographyId: choreoId,
        stepId: stepId,
        position: _requireInt(map, 'position'),
      );
    }).toList();
  }

  List<ChoreographyVideo> _parseChoreographyVideos(
    dynamic raw, {
    required Set<int> validChoreoIds,
  }) {
    if (raw == null) return <ChoreographyVideo>[];
    final list = _requireList(raw, 'choreographyVideos');
    final seenIds = <int>{};
    final seenPaths = <String>{};
    return list.map((item) {
      final map = _requireMap(item, 'choreographyVideos');
      final id = _requireInt(map, 'id');
      if (!seenIds.add(id)) {
        throw FormatException('Duplikat ID wideo choreografii: $id.');
      }
      final choreographyId = _requireInt(map, 'choreographyId');
      if (!validChoreoIds.contains(choreographyId)) {
        throw const FormatException(
          'Niespójne powiązanie pliku wideo z choreografią w kopii.',
        );
      }
      final safePath = _normalizeSafeVideoPath(
        _requireString(map, 'relativePath'),
      );
      if (safePath == null || !seenPaths.add(safePath)) {
        throw const FormatException(
          'Nieprawidłowa ścieżka pliku wideo choreografii w kopii.',
        );
      }
      return ChoreographyVideo(
        id: id,
        choreographyId: choreographyId,
        relativePath: safePath,
        originalName: map['originalName'] as String?,
        durationMs: map['durationMs'] as int?,
        sizeBytes: map['sizeBytes'] as int?,
        createdAt: _requireInt(map, 'createdAt'),
      );
    }).toList();
  }

  List<StepVideo> _parseStepVideos(
    dynamic raw, {
    required Set<int> validStepIds,
  }) {
    if (raw == null) return <StepVideo>[];
    final list = _requireList(raw, 'stepVideos');
    final seenIds = <int>{};
    final seenPaths = <String>{};
    return list.map((item) {
      final map = _requireMap(item, 'stepVideos');
      final id = _requireInt(map, 'id');
      if (!seenIds.add(id)) {
        throw FormatException('Duplikat ID wideo: $id.');
      }
      final stepId = _requireInt(map, 'stepId');
      if (!validStepIds.contains(stepId)) {
        throw const FormatException(
          'Niespójne powiązanie pliku wideo z krokiem w kopii.',
        );
      }
      final safePath = _normalizeSafeVideoPath(
        _requireString(map, 'relativePath'),
      );
      if (safePath == null || !seenPaths.add(safePath)) {
        throw const FormatException(
          'Nieprawidłowa ścieżka pliku wideo w kopii.',
        );
      }
      return StepVideo(
        id: id,
        stepId: stepId,
        relativePath: safePath,
        originalName: map['originalName'] as String?,
        durationMs: map['durationMs'] as int?,
        sizeBytes: map['sizeBytes'] as int?,
        createdAt: _requireInt(map, 'createdAt'),
      );
    }).toList();
  }

  List<KttMonth> _parseKttMonths(dynamic raw) {
    final list = _requireList(raw, 'kttMonths');
    final seenIds = <int>{};
    final seenYearMonths = <String>{};
    return list.map((item) {
      final map = _requireMap(item, 'kttMonths');
      final id = _requireInt(map, 'id');
      if (!seenIds.add(id)) {
        throw FormatException('Duplikat ID miesiąca KTT: $id.');
      }
      final yearMonth = _requireString(map, 'yearMonth');
      if (!seenYearMonths.add(yearMonth)) {
        throw FormatException('Duplikat miesiąca KTT: $yearMonth.');
      }
      final basePricePln = _requireInt(map, 'basePricePln');
      if (basePricePln < KttRepository.minBasePricePln ||
          basePricePln > KttRepository.maxBasePricePln) {
        throw FormatException(
          'Nieprawidłowa cena bazowa KTT w miesiącu $yearMonth.',
        );
      }
      final checkIns = _requireInt(map, 'checkIns');
      if (checkIns < 0) {
        throw FormatException('Ujemna liczba wejść KTT w miesiącu $yearMonth.');
      }
      return KttMonth(
        id: id,
        yearMonth: yearMonth,
        basePricePln: basePricePln,
        checkIns: checkIns,
        isPaid: map['isPaid'] == true,
        paidAt: map['paidAt'] as int?,
        updatedAt: _requireInt(map, 'updatedAt'),
      );
    }).toList();
  }

  List<AppSetting> _parseAppSettings(dynamic raw) {
    if (raw == null) return <AppSetting>[];
    final list = _requireList(raw, 'appSettings');
    final seenKeys = <String>{};
    return list.map((item) {
      final map = _requireMap(item, 'appSettings');
      final key = _requireString(map, 'key');
      if (!seenKeys.add(key)) {
        throw FormatException('Duplikat ustawienia: $key.');
      }
      return AppSetting(key: key, value: _requireString(map, 'value'));
    }).toList();
  }

  static String? _normalizeSafeVideoPath(String rawPath) {
    final normalized = rawPath.replaceAll('\\', '/').trim();
    if (!normalized.startsWith('videos/')) return null;
    if (normalized.contains('..') || normalized.startsWith('/')) return null;
    final parts = normalized.split('/');
    if (parts.length != 2 || parts[1].isEmpty || parts[1] == '.') return null;
    return normalized;
  }

  static List<dynamic> _requireList(dynamic raw, String section) {
    if (raw is! List<dynamic>) {
      throw FormatException('Brak lub błędny format sekcji $section.');
    }
    return raw;
  }

  static Map<String, dynamic> _requireMap(dynamic raw, String section) {
    if (raw is! Map<String, dynamic>) {
      throw FormatException('Nieprawidłowy wpis w sekcji $section.');
    }
    return raw;
  }

  static int _requireInt(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! int) {
      throw FormatException('Brak lub błędna wartość pola $key.');
    }
    return value;
  }

  static String _requireString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw FormatException('Brak lub błędna wartość pola $key.');
    }
    return value;
  }
}
