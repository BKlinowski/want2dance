import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:want2dance/core/database/seed_steps.dart';
import 'package:want2dance/core/database/tables.dart';
import 'package:want2dance/core/models/dance_style.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    DanceSteps,
    StepVideos,
    Choreographies,
    ChoreographySteps,
    KttMonths,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  factory AppDatabase.defaults() => AppDatabase(
    driftDatabase(
      name: 'want2dance',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await seedInitialSteps(this);
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await seedInitialSteps(this);
    },
  );
}
