import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/media/video_storage_service.dart';
import 'package:want2dance/features/backup/data/backup_service.dart';
import 'package:want2dance/features/choreo/data/choreo_repository.dart';
import 'package:want2dance/features/ktt/data/ktt_repository.dart';
import 'package:want2dance/features/steps/data/steps_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.defaults();
  ref.onDispose(db.close);
  return db;
});

final videoStorageServiceProvider = Provider<VideoStorageService>(
  (ref) => VideoStorageService(),
);

final kttRepositoryProvider = Provider<KttRepository>(
  (ref) => KttRepository(ref.watch(appDatabaseProvider)),
);

final stepsRepositoryProvider = Provider<StepsRepository>(
  (ref) => StepsRepository(ref.watch(appDatabaseProvider)),
);

final choreoRepositoryProvider = Provider<ChoreoRepository>(
  (ref) => ChoreoRepository(ref.watch(appDatabaseProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    ref.watch(appDatabaseProvider),
    ref.watch(videoStorageServiceProvider),
  ),
);
