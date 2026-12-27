import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/providers.dart';

typedef StepsFilter = ({DanceStyle style, String query});
typedef AllStepsFilter = ({DanceCategory? category, String query});

final allStepsProvider = StreamProvider.family<List<DanceStep>, AllStepsFilter>(
  (ref, filter) => ref
      .watch(stepsRepositoryProvider)
      .watchAllSteps(category: filter.category, query: filter.query),
);

final stepsByStyleProvider =
    StreamProvider.family<List<DanceStep>, StepsFilter>(
      (ref, filter) => ref
          .watch(stepsRepositoryProvider)
          .watchStepsByStyle(filter.style, query: filter.query),
    );

final stepByIdProvider = StreamProvider.family<DanceStep?, int>(
  (ref, stepId) => ref.watch(stepsRepositoryProvider).watchStepById(stepId),
);

final stepVideosProvider = StreamProvider.family<List<StepVideo>, int>(
  (ref, stepId) =>
      ref.watch(stepsRepositoryProvider).watchVideosForStep(stepId),
);

final stepCountByStyleProvider = StreamProvider.family<int, DanceStyle>(
  (ref, style) => ref
      .watch(stepsRepositoryProvider)
      .watchStepsByStyle(style)
      .map((steps) => steps.length),
);
