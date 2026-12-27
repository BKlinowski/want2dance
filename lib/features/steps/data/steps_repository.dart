import 'package:drift/drift.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/database/tables.dart';
import 'package:want2dance/core/models/dance_style.dart';

class StepChoreographyUsage {
  const StepChoreographyUsage({
    required this.choreographyId,
    required this.choreographyName,
    required this.danceStyle,
    required this.occurrenceCount,
  });

  final int choreographyId;
  final String choreographyName;
  final DanceStyle danceStyle;
  final int occurrenceCount;
}

class StepsRepository {
  StepsRepository(this._db);

  final AppDatabase _db;

  Stream<List<DanceStep>> watchAllSteps({
    DanceCategory? category,
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final statement = _db.select(_db.danceSteps)
      ..orderBy([
        (t) => OrderingTerm.asc(t.name),
        (t) => OrderingTerm.asc(t.id),
      ]);
    if (category != null) {
      statement.where((t) => t.category.equalsValue(category));
    }

    return statement.watch().map((rows) {
      if (normalizedQuery.isEmpty) {
        return rows;
      }

      // Filter in Dart so Polish diacritics are matched case-insensitively.
      return rows.where((step) {
        return step.name.toLowerCase().contains(normalizedQuery) ||
            step.notesPlainText.toLowerCase().contains(normalizedQuery) ||
            step.danceStyle.displayName.toLowerCase().contains(normalizedQuery);
      }).toList();
    });
  }

  Stream<List<DanceStep>> watchStepsByStyle(
    DanceStyle style, {
    String query = '',
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final statement = _db.select(_db.danceSteps)
      ..where((t) => t.danceStyle.equalsValue(style))
      ..orderBy([
        (t) => OrderingTerm.asc(t.name),
        (t) => OrderingTerm.asc(t.id),
      ]);

    return statement.watch().map((rows) {
      if (normalizedQuery.isEmpty) {
        return rows;
      }

      // Filter in Dart so Polish diacritics are matched case-insensitively.
      return rows.where((step) {
        return step.name.toLowerCase().contains(normalizedQuery) ||
            step.notesPlainText.toLowerCase().contains(normalizedQuery);
      }).toList();
    });
  }

  Stream<DanceStep?> watchStepById(int id) {
    final statement = _db.select(_db.danceSteps)..where((t) => t.id.equals(id));
    return statement.watchSingleOrNull();
  }

  Future<DanceStep> createStep({
    required String name,
    required DanceStyle danceStyle,
    String? iconKey,
    String? notesJson,
    String? notesPlainText,
  }) async {
    final trimmedName = _requireNonEmptyName(name);
    final now = DateTime.now().millisecondsSinceEpoch;

    return _db
        .into(_db.danceSteps)
        .insertReturning(
          DanceStepsCompanion.insert(
            name: trimmedName,
            category: danceStyle.danceCategory,
            danceStyle: danceStyle,
            iconKey: Value(iconKey),
            notesJson: Value(notesJson ?? defaultStepNotesJson),
            notesPlainText: Value(notesPlainText ?? ''),
            isSeeded: const Value(false),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<DanceStep> updateStep({
    required int id,
    String? name,
    String? iconKey,
    bool clearIconKey = false,
    String? notesJson,
    String? notesPlainText,
  }) async {
    final trimmedName = name != null ? _requireNonEmptyName(name) : null;

    return _db.transaction(() async {
      await _requireStep(id);

      final now = DateTime.now().millisecondsSinceEpoch;
      final companion = DanceStepsCompanion(
        name: trimmedName != null ? Value(trimmedName) : const Value.absent(),
        iconKey: clearIconKey
            ? const Value(null)
            : (iconKey != null ? Value(iconKey) : const Value.absent()),
        notesJson: notesJson != null ? Value(notesJson) : const Value.absent(),
        notesPlainText: notesPlainText != null
            ? Value(notesPlainText)
            : const Value.absent(),
        updatedAt: Value(now),
      );

      final rows = await (_db.update(
        _db.danceSteps,
      )..where((t) => t.id.equals(id))).writeReturning(companion);
      return rows.single;
    });
  }

  Future<List<StepChoreographyUsage>> getChoreographyUsages(int stepId) async {
    final query = _db.select(_db.choreographySteps).join([
      innerJoin(
        _db.choreographies,
        _db.choreographies.id.equalsExp(_db.choreographySteps.choreographyId),
      ),
    ])..where(_db.choreographySteps.stepId.equals(stepId));

    final rows = await query.get();
    final countsByChoreoId = <int, int>{};
    final choreosById = <int, Choreography>{};

    for (final row in rows) {
      final choreography = row.readTable(_db.choreographies);
      choreosById[choreography.id] = choreography;
      countsByChoreoId[choreography.id] =
          (countsByChoreoId[choreography.id] ?? 0) + 1;
    }

    final usages = countsByChoreoId.entries.map((entry) {
      final choreo = choreosById[entry.key]!;
      return StepChoreographyUsage(
        choreographyId: choreo.id,
        choreographyName: choreo.name,
        danceStyle: choreo.danceStyle,
        occurrenceCount: entry.value,
      );
    }).toList();

    usages.sort((a, b) => a.choreographyName.compareTo(b.choreographyName));
    return usages;
  }

  /// Deletes the step inside a transaction (cascading `choreography_steps` and
  /// `step_videos`) and returns the removed video relative paths so the caller
  /// can delete physical files after commit.
  Future<List<String>> deleteStep(int id) async {
    return _db.transaction(() async {
      final videos = await (_db.select(
        _db.stepVideos,
      )..where((t) => t.stepId.equals(id))).get();
      final relativePaths = videos.map((video) => video.relativePath).toList();

      await (_db.delete(_db.danceSteps)..where((t) => t.id.equals(id))).go();
      return relativePaths;
    });
  }

  Stream<List<StepVideo>> watchVideosForStep(int stepId) {
    final query = _db.select(_db.stepVideos)
      ..where((t) => t.stepId.equals(stepId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch();
  }

  Future<StepVideo> addVideo({
    required int stepId,
    required String relativePath,
    String? originalName,
    int? durationMs,
    int? sizeBytes,
  }) async {
    final trimmedPath = relativePath.trim();
    if (trimmedPath.isEmpty) {
      throw ArgumentError.value(
        relativePath,
        'relativePath',
        'Must not be empty.',
      );
    }

    return _db.transaction(() async {
      await _requireStep(stepId);

      final now = DateTime.now().millisecondsSinceEpoch;
      return _db
          .into(_db.stepVideos)
          .insertReturning(
            StepVideosCompanion.insert(
              stepId: stepId,
              relativePath: trimmedPath,
              originalName: Value(originalName),
              durationMs: Value(durationMs),
              sizeBytes: Value(sizeBytes),
              createdAt: now,
            ),
          );
    });
  }

  /// Renames a stored video attachment's display name.
  Future<StepVideo> renameVideo({
    required int videoId,
    required String name,
  }) async {
    final trimmedName = _requireNonEmptyName(name);
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.stepVideos,
      )..where((t) => t.id.equals(videoId))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Step video with id $videoId was not found.');
      }

      final rows =
          await (_db.update(
            _db.stepVideos,
          )..where((t) => t.id.equals(videoId))).writeReturning(
            StepVideosCompanion(originalName: Value(trimmedName)),
          );
      return rows.single;
    });
  }

  /// Deletes the video record and returns its relative path so the caller can
  /// remove the physical file after commit.
  Future<String?> deleteVideo(int videoId) async {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.stepVideos,
      )..where((t) => t.id.equals(videoId))).getSingleOrNull();
      if (existing == null) {
        return null;
      }

      await (_db.delete(
        _db.stepVideos,
      )..where((t) => t.id.equals(videoId))).go();
      return existing.relativePath;
    });
  }

  Future<Set<String>> getAllVideoRelativePaths() async {
    final rows = await _db.select(_db.stepVideos).get();
    return rows.map((row) => row.relativePath).toSet();
  }

  Future<DanceStep> _requireStep(int id) async {
    final step = await (_db.select(
      _db.danceSteps,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (step == null) {
      throw StateError('Dance step with id $id was not found.');
    }
    return step;
  }

  static String _requireNonEmptyName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Step name must not be empty.');
    }
    return trimmed;
  }
}
