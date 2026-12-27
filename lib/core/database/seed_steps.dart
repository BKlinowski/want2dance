import 'package:drift/drift.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/database/tables.dart';
import 'package:want2dance/core/models/dance_style.dart';

class StepSeedItem {
  const StepSeedItem({
    required this.name,
    required this.danceStyle,
    this.notesPlainText = '',
    this.notesJson = defaultStepNotesJson,
    this.iconKey,
  });

  final String name;
  final DanceStyle danceStyle;
  final String notesPlainText;
  final String notesJson;
  final String? iconKey;
}

/// Intentionally empty until initial step catalog is confirmed with the user.
const List<StepSeedItem> initialStepSeeds = [];

Future<void> seedInitialSteps(AppDatabase db) async {
  if (initialStepSeeds.isEmpty) {
    return;
  }

  await db.transaction(() async {
    final existingRows = await db.select(db.danceSteps).get();
    final existingKeys = existingRows
        .where((row) => row.isSeeded)
        .map((row) => _seedKey(row.danceStyle, row.name))
        .toSet();

    final now = DateTime.now().millisecondsSinceEpoch;
    final toInsert = <DanceStepsCompanion>[];

    for (final item in initialStepSeeds) {
      final trimmedName = item.name.trim();
      if (trimmedName.isEmpty) {
        continue;
      }

      final key = _seedKey(item.danceStyle, trimmedName);
      if (!existingKeys.add(key)) {
        continue;
      }

      toInsert.add(
        DanceStepsCompanion.insert(
          name: trimmedName,
          category: item.danceStyle.danceCategory,
          danceStyle: item.danceStyle,
          notesJson: Value(item.notesJson),
          notesPlainText: Value(item.notesPlainText),
          iconKey: Value(item.iconKey),
          isSeeded: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    if (toInsert.isNotEmpty) {
      await db.batch((batch) {
        batch.insertAll(db.danceSteps, toInsert);
      });
    }
  });
}

String _seedKey(DanceStyle style, String name) =>
    '${style.name}\u0000${name.trim().toLowerCase()}';
