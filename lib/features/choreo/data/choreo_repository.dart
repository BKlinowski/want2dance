import 'package:drift/drift.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';

class ChoreographyStepEntry {
  const ChoreographyStepEntry({
    required this.entryId,
    required this.choreographyId,
    required this.position,
    required this.step,
  });

  final int entryId;
  final int choreographyId;
  final int position;
  final DanceStep step;
}

class ChoreoRepository {
  ChoreoRepository(this._db);

  final AppDatabase _db;

  Stream<List<Choreography>> watchChoreographiesByStyle(DanceStyle style) {
    final query = _db.select(_db.choreographies)
      ..where((t) => t.danceStyle.equalsValue(style))
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]);
    return query.watch();
  }

  Stream<Choreography?> watchChoreographyById(int id) {
    final query = _db.select(_db.choreographies)..where((t) => t.id.equals(id));
    return query.watchSingleOrNull();
  }

  Future<Choreography> createChoreography({
    required String name,
    required DanceStyle danceStyle,
  }) async {
    final trimmedName = _requireNonEmptyName(name);

    return _db.transaction(() async {
      final maxOrderExpr = _db.choreographies.sortOrder.max();
      final maxOrderRow =
          await (_db.selectOnly(_db.choreographies)
                ..addColumns([maxOrderExpr])
                ..where(_db.choreographies.danceStyle.equalsValue(danceStyle)))
              .getSingle();
      final nextSortOrder = (maxOrderRow.read(maxOrderExpr) ?? -1) + 1;
      final now = DateTime.now().millisecondsSinceEpoch;

      return _db
          .into(_db.choreographies)
          .insertReturning(
            ChoreographiesCompanion.insert(
              name: trimmedName,
              category: danceStyle.danceCategory,
              danceStyle: danceStyle,
              sortOrder: Value(nextSortOrder),
              createdAt: now,
              updatedAt: now,
            ),
          );
    });
  }

  Future<Choreography> renameChoreography({
    required int id,
    required String name,
  }) async {
    final trimmedName = _requireNonEmptyName(name);

    return _db.transaction(() async {
      await _requireChoreography(id);

      final now = DateTime.now().millisecondsSinceEpoch;
      final rows =
          await (_db.update(
            _db.choreographies,
          )..where((t) => t.id.equals(id))).writeReturning(
            ChoreographiesCompanion(
              name: Value(trimmedName),
              updatedAt: Value(now),
            ),
          );
      return rows.single;
    });
  }

  Future<Choreography> updateChoreographyNotes({
    required int id,
    required String notesJson,
    required String notesPlainText,
  }) async {
    return _db.transaction(() async {
      await _requireChoreography(id);

      final now = DateTime.now().millisecondsSinceEpoch;
      final rows =
          await (_db.update(
            _db.choreographies,
          )..where((t) => t.id.equals(id))).writeReturning(
            ChoreographiesCompanion(
              notesJson: Value(notesJson),
              notesPlainText: Value(notesPlainText),
              updatedAt: Value(now),
            ),
          );
      return rows.single;
    });
  }

  /// Deletes the choreography inside a transaction (cascading
  /// `choreography_steps` and `choreography_videos`) and returns the removed
  /// video relative paths so the caller can delete physical files after commit.
  Future<List<String>> deleteChoreography(int id) async {
    return _db.transaction(() async {
      final videos = await (_db.select(
        _db.choreographyVideos,
      )..where((t) => t.choreographyId.equals(id))).get();
      final relativePaths = videos.map((video) => video.relativePath).toList();

      await (_db.delete(
        _db.choreographies,
      )..where((t) => t.id.equals(id))).go();
      return relativePaths;
    });
  }

  Stream<List<ChoreographyVideo>> watchVideosForChoreography(
    int choreographyId,
  ) {
    final query = _db.select(_db.choreographyVideos)
      ..where((t) => t.choreographyId.equals(choreographyId))
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.id),
      ]);
    return query.watch();
  }

  Future<ChoreographyVideo> addVideo({
    required int choreographyId,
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
      await _requireChoreography(choreographyId);

      final now = DateTime.now().millisecondsSinceEpoch;
      return _db
          .into(_db.choreographyVideos)
          .insertReturning(
            ChoreographyVideosCompanion.insert(
              choreographyId: choreographyId,
              relativePath: trimmedPath,
              originalName: Value(originalName),
              durationMs: Value(durationMs),
              sizeBytes: Value(sizeBytes),
              createdAt: now,
            ),
          );
    });
  }

  /// Renames a stored choreography video attachment's display name.
  Future<ChoreographyVideo> renameVideo({
    required int videoId,
    required String name,
  }) async {
    final trimmedName = _requireNonEmptyName(name);
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.choreographyVideos,
      )..where((t) => t.id.equals(videoId))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Choreography video with id $videoId was not found.');
      }

      final rows =
          await (_db.update(
            _db.choreographyVideos,
          )..where((t) => t.id.equals(videoId))).writeReturning(
            ChoreographyVideosCompanion(originalName: Value(trimmedName)),
          );
      return rows.single;
    });
  }

  /// Deletes the video record and returns its relative path so the caller can
  /// remove the physical file after commit.
  Future<String?> deleteVideo(int videoId) async {
    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.choreographyVideos,
      )..where((t) => t.id.equals(videoId))).getSingleOrNull();
      if (existing == null) {
        return null;
      }

      await (_db.delete(
        _db.choreographyVideos,
      )..where((t) => t.id.equals(videoId))).go();
      return existing.relativePath;
    });
  }

  Future<Set<String>> getAllVideoRelativePaths() async {
    final rows = await _db.select(_db.choreographyVideos).get();
    return rows.map((row) => row.relativePath).toSet();
  }

  Future<void> reorderChoreographies(List<int> orderedIds) async {
    if (orderedIds.isEmpty) {
      return;
    }
    _ensureNoDuplicates(orderedIds, 'orderedIds');

    await _db.transaction(() async {
      final now = DateTime.now().millisecondsSinceEpoch;
      for (var index = 0; index < orderedIds.length; index++) {
        await (_db.update(
          _db.choreographies,
        )..where((t) => t.id.equals(orderedIds[index]))).write(
          ChoreographiesCompanion(
            sortOrder: Value(index),
            updatedAt: Value(now),
          ),
        );
      }
    });
  }

  Stream<List<ChoreographyStepEntry>> watchChoreographySteps(
    int choreographyId,
  ) {
    final query =
        _db.select(_db.choreographySteps).join([
            innerJoin(
              _db.danceSteps,
              _db.danceSteps.id.equalsExp(_db.choreographySteps.stepId),
            ),
          ])
          ..where(_db.choreographySteps.choreographyId.equals(choreographyId))
          ..orderBy([
            OrderingTerm.asc(_db.choreographySteps.position),
            OrderingTerm.asc(_db.choreographySteps.id),
          ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        final entry = row.readTable(_db.choreographySteps);
        final step = row.readTable(_db.danceSteps);
        return ChoreographyStepEntry(
          entryId: entry.id,
          choreographyId: entry.choreographyId,
          position: entry.position,
          step: step,
        );
      }).toList();
    });
  }

  Future<ChoreographyStep> addStepToChoreography({
    required int choreographyId,
    required int stepId,
  }) async {
    return _db.transaction(() async {
      final choreography = await _requireChoreography(choreographyId);
      final step = await _requireStep(stepId);

      if (step.danceStyle != choreography.danceStyle) {
        throw ArgumentError(
          'Step style (${step.danceStyle.name}) does not match choreography '
          'style (${choreography.danceStyle.name}).',
        );
      }

      final maxPosExpr = _db.choreographySteps.position.max();
      final maxPosRow =
          await (_db.selectOnly(_db.choreographySteps)
                ..addColumns([maxPosExpr])
                ..where(
                  _db.choreographySteps.choreographyId.equals(choreographyId),
                ))
              .getSingle();
      final nextPosition = (maxPosRow.read(maxPosExpr) ?? -1) + 1;
      final now = DateTime.now().millisecondsSinceEpoch;

      final inserted = await _db
          .into(_db.choreographySteps)
          .insertReturning(
            ChoreographyStepsCompanion.insert(
              choreographyId: choreographyId,
              stepId: stepId,
              position: nextPosition,
            ),
          );

      await (_db.update(_db.choreographies)
            ..where((t) => t.id.equals(choreographyId)))
          .write(ChoreographiesCompanion(updatedAt: Value(now)));

      return inserted;
    });
  }

  Future<void> removeChoreographyStep(int entryId) async {
    await _db.transaction(() async {
      final entry = await (_db.select(
        _db.choreographySteps,
      )..where((t) => t.id.equals(entryId))).getSingleOrNull();
      if (entry == null) {
        return;
      }

      await (_db.delete(
        _db.choreographySteps,
      )..where((t) => t.id.equals(entryId))).go();

      final remaining =
          await (_db.select(_db.choreographySteps)
                ..where((t) => t.choreographyId.equals(entry.choreographyId))
                ..orderBy([
                  (t) => OrderingTerm.asc(t.position),
                  (t) => OrderingTerm.asc(t.id),
                ]))
              .get();

      for (var index = 0; index < remaining.length; index++) {
        if (remaining[index].position == index) {
          continue;
        }
        await (_db.update(_db.choreographySteps)
              ..where((t) => t.id.equals(remaining[index].id)))
            .write(ChoreographyStepsCompanion(position: Value(index)));
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      await (_db.update(_db.choreographies)
            ..where((t) => t.id.equals(entry.choreographyId)))
          .write(ChoreographiesCompanion(updatedAt: Value(now)));
    });
  }

  Future<void> reorderChoreographySteps({
    required int choreographyId,
    required List<int> orderedEntryIds,
  }) async {
    _ensureNoDuplicates(orderedEntryIds, 'orderedEntryIds');

    await _db.transaction(() async {
      await _requireChoreography(choreographyId);

      final existing = await (_db.select(
        _db.choreographySteps,
      )..where((t) => t.choreographyId.equals(choreographyId))).get();
      final existingIds = existing.map((entry) => entry.id).toSet();
      final requestedIds = orderedEntryIds.toSet();

      if (existingIds.length != requestedIds.length ||
          !existingIds.containsAll(requestedIds)) {
        throw ArgumentError.value(
          orderedEntryIds,
          'orderedEntryIds',
          'Must contain every entry ID belonging to choreography $choreographyId.',
        );
      }

      for (var index = 0; index < orderedEntryIds.length; index++) {
        await (_db.update(_db.choreographySteps)
              ..where((t) => t.id.equals(orderedEntryIds[index])))
            .write(ChoreographyStepsCompanion(position: Value(index)));
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      await (_db.update(_db.choreographies)
            ..where((t) => t.id.equals(choreographyId)))
          .write(ChoreographiesCompanion(updatedAt: Value(now)));
    });
  }

  Future<Choreography> _requireChoreography(int id) async {
    final choreography = await (_db.select(
      _db.choreographies,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (choreography == null) {
      throw StateError('Choreography with id $id was not found.');
    }
    return choreography;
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
      throw ArgumentError.value(
        name,
        'name',
        'Choreography name must not be empty.',
      );
    }
    return trimmed;
  }

  static void _ensureNoDuplicates(List<int> ids, String argName) {
    if (ids.toSet().length != ids.length) {
      throw ArgumentError.value(
        ids,
        argName,
        'Must not contain duplicate IDs.',
      );
    }
  }
}
