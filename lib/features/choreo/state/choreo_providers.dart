import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/features/choreo/data/choreo_repository.dart';

final choreographiesByStyleProvider =
    StreamProvider.family<List<Choreography>, DanceStyle>((ref, style) {
      return ref
          .watch(choreoRepositoryProvider)
          .watchChoreographiesByStyle(style);
    });

final choreoCountByStyleProvider = Provider.family<AsyncValue<int>, DanceStyle>(
  (ref, style) {
    return ref
        .watch(choreographiesByStyleProvider(style))
        .whenData((items) => items.length);
  },
);

final choreographyByIdProvider = StreamProvider.family<Choreography?, int>((
  ref,
  choreographyId,
) {
  return ref
      .watch(choreoRepositoryProvider)
      .watchChoreographyById(choreographyId);
});

final choreographyStepsProvider =
    StreamProvider.family<List<ChoreographyStepEntry>, int>((
      ref,
      choreographyId,
    ) {
      return ref
          .watch(choreoRepositoryProvider)
          .watchChoreographySteps(choreographyId);
    });

final choreographyVideosProvider =
    StreamProvider.family<List<ChoreographyVideo>, int>((ref, choreographyId) {
      return ref
          .watch(choreoRepositoryProvider)
          .watchVideosForChoreography(choreographyId);
    });

/// Local steps stream for the choreography editor picker sheet so this feature
/// only depends on the shared `StepsRepository` contract.
final choreoAvailableStepsProvider =
    StreamProvider.family<List<DanceStep>, ({DanceStyle style, String query})>((
      ref,
      params,
    ) {
      return ref
          .watch(stepsRepositoryProvider)
          .watchStepsByStyle(params.style, query: params.query);
    });

/// Formats choreography counts using Polish pluralization rules.
String formatChoreoCount(int count) {
  if (count <= 0) {
    return 'Brak choreografii';
  }
  if (count == 1) {
    return '1 choreografia';
  }
  final mod100 = count % 100;
  final mod10 = count % 10;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count choreografie';
  }
  return '$count choreografii';
}

/// Formats step counts using Polish pluralization rules.
String formatChoreoStepCount(int count) {
  if (count <= 0) {
    return 'Brak kroków';
  }
  if (count == 1) {
    return '1 krok';
  }
  final mod100 = count % 100;
  final mod10 = count % 10;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count kroki';
  }
  return '$count kroków';
}

/// Resolves an optional persisted step `iconKey` to a Material icon.
/// Returns null when unset or unrecognized so callers fall back gracefully.
IconData? resolveChoreoStepIcon(String? iconKey) {
  return switch (iconKey) {
    'music' => Icons.music_note_rounded,
    'star' => Icons.star_rounded,
    'favorite' => Icons.favorite_rounded,
    'bolt' => Icons.bolt_rounded,
    'flag' => Icons.flag_rounded,
    'run' || 'directions_run' => Icons.directions_run_rounded,
    'walk' || 'directions_walk' => Icons.directions_walk_rounded,
    'refresh' || 'spin' => Icons.refresh_rounded,
    'turn_right' => Icons.turn_right_rounded,
    'turn_left' => Icons.turn_left_rounded,
    'swap' || 'swap_horiz' => Icons.swap_horiz_rounded,
    'sparkle' || 'auto_awesome' => Icons.auto_awesome_rounded,
    'fire' || 'local_fire_department' => Icons.local_fire_department_rounded,
    'extension' => Icons.extension_rounded,
    _ => null,
  };
}
