import 'package:drift/drift.dart';
import 'package:want2dance/core/models/dance_style.dart';

const String defaultStepNotesJson = '[{"insert":"\\n"}]';

@TableIndex(name: 'idx_dance_steps_style_name', columns: {#danceStyle, #name})
class DanceSteps extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get category => textEnum<DanceCategory>()();
  TextColumn get danceStyle => textEnum<DanceStyle>()();
  TextColumn get notesJson =>
      text().withDefault(const Constant(defaultStepNotesJson))();
  TextColumn get notesPlainText => text().withDefault(const Constant(''))();
  TextColumn get iconKey => text().nullable()();
  BoolColumn get isSeeded => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@TableIndex(name: 'idx_step_videos_step_id', columns: {#stepId})
class StepVideos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get stepId =>
      integer().references(DanceSteps, #id, onDelete: KeyAction.cascade)();
  TextColumn get relativePath => text().unique()();
  TextColumn get originalName => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  IntColumn get createdAt => integer()();
}

@DataClassName('Choreography')
@TableIndex(
  name: 'idx_choreographies_style_sort',
  columns: {#danceStyle, #sortOrder},
)
class Choreographies extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get category => textEnum<DanceCategory>()();
  TextColumn get danceStyle => textEnum<DanceStyle>()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get notesJson =>
      text().withDefault(const Constant(defaultStepNotesJson))();
  TextColumn get notesPlainText => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

@TableIndex(
  name: 'idx_choreography_videos_choreo_id',
  columns: {#choreographyId},
)
class ChoreographyVideos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get choreographyId =>
      integer().references(Choreographies, #id, onDelete: KeyAction.cascade)();
  TextColumn get relativePath => text().unique()();
  TextColumn get originalName => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get sizeBytes => integer().nullable()();
  IntColumn get createdAt => integer()();
}

@TableIndex(
  name: 'idx_choreography_steps_choreo_pos',
  columns: {#choreographyId, #position},
)
@TableIndex(name: 'idx_choreography_steps_step_id', columns: {#stepId})
class ChoreographySteps extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get choreographyId =>
      integer().references(Choreographies, #id, onDelete: KeyAction.cascade)();
  IntColumn get stepId =>
      integer().references(DanceSteps, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
}

class KttMonths extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get yearMonth => text().unique()();
  IntColumn get basePricePln => integer().customConstraint(
    'NOT NULL CHECK (base_price_pln >= 10 AND base_price_pln <= 500)',
  )();
  IntColumn get checkIns =>
      integer().customConstraint('NOT NULL DEFAULT 0 CHECK (check_ins >= 0)')();
  BoolColumn get isPaid => boolean().withDefault(const Constant(false))();
  IntColumn get paidAt => integer().nullable()();
  IntColumn get updatedAt => integer()();
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
