import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/database/seed_steps.dart';
import 'package:want2dance/core/media/video_storage_service.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/features/backup/data/backup_service.dart';
import 'package:want2dance/features/choreo/data/choreo_repository.dart';
import 'package:want2dance/features/ktt/data/ktt_repository.dart';
import 'package:want2dance/features/steps/data/steps_repository.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  late Directory sourceMediaDir;
  late Directory targetMediaDir;
  late Directory tempExportDir;
  late AppDatabase sourceDb;
  late AppDatabase targetDb;
  late VideoStorageService sourceVideoStorage;
  late VideoStorageService targetVideoStorage;
  late BackupService sourceBackup;
  late BackupService targetBackup;

  setUp(() async {
    sourceMediaDir = await Directory.systemTemp.createTemp('w2d_src_media_');
    targetMediaDir = await Directory.systemTemp.createTemp('w2d_dst_media_');
    tempExportDir = await Directory.systemTemp.createTemp('w2d_export_');

    sourceDb = AppDatabase(NativeDatabase.memory());
    targetDb = AppDatabase(NativeDatabase.memory());

    sourceVideoStorage = VideoStorageService(
      baseDirectoryProvider: () async => sourceMediaDir,
    );
    targetVideoStorage = VideoStorageService(
      baseDirectoryProvider: () async => targetMediaDir,
    );

    sourceBackup = BackupService(sourceDb, sourceVideoStorage);
    targetBackup = BackupService(targetDb, targetVideoStorage);
  });

  tearDown(() async {
    await sourceDb.close();
    await targetDb.close();
    for (final dir in [sourceMediaDir, targetMediaDir, tempExportDir]) {
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }
  });

  Future<({DanceStep step, Choreography choreo, ImportedVideo video})>
  populateSampleData() async {
    final stepsRepo = StepsRepository(sourceDb);
    final choreoRepo = ChoreoRepository(sourceDb);
    final kttRepo = KttRepository(sourceDb);

    // Delete one seeded step to verify restore keeps the deletion intact.
    final seeded = await sourceDb.select(sourceDb.danceSteps).get();
    await stepsRepo.deleteStep(seeded.first.id);

    final customStep = await stepsRepo.createStep(
      name: 'Custom Rumba Figure',
      danceStyle: DanceStyle.rumba,
      notesJson: '[{"insert":"Keep hips grounded\\n"}]',
      notesPlainText: 'Keep hips grounded',
    );

    final pickedVideo = File(p.join(tempExportDir.path, 'sample.mp4'));
    await pickedVideo.writeAsBytes([10, 20, 30, 40, 50]);
    final imported = await sourceVideoStorage.importVideo(pickedVideo.path);
    await stepsRepo.addVideo(
      stepId: customStep.id,
      relativePath: imported.relativePath,
      originalName: imported.originalName,
      sizeBytes: imported.sizeBytes,
    );

    final choreo = await choreoRepo.createChoreography(
      name: 'Evening Rumba',
      danceStyle: DanceStyle.rumba,
    );
    await choreoRepo.updateChoreographyNotes(
      id: choreo.id,
      notesJson: '[{"insert":"Cue music on 4\\n"}]',
      notesPlainText: 'Cue music on 4',
    );
    final choreoClip = File(p.join(tempExportDir.path, 'choreo_full.mp4'));
    await choreoClip.writeAsBytes([99, 88, 77]);
    final importedChoreoVideo = await sourceVideoStorage.importVideo(
      choreoClip.path,
    );
    await choreoRepo.addVideo(
      choreographyId: choreo.id,
      relativePath: importedChoreoVideo.relativePath,
      originalName: importedChoreoVideo.originalName,
      sizeBytes: importedChoreoVideo.sizeBytes,
    );
    await choreoRepo.addStepToChoreography(
      choreographyId: choreo.id,
      stepId: customStep.id,
    );
    await choreoRepo.addStepToChoreography(
      choreographyId: choreo.id,
      stepId: customStep.id,
    );

    final month = await kttRepo.ensureMonth('2026-11');
    await kttRepo.updateBasePrice(monthId: month.id, basePricePln: 180);
    await kttRepo.incrementCheckIns(month.id);
    await kttRepo.setPaidStatus(monthId: month.id, isPaid: true);

    return (step: customStep, choreo: choreo, video: imported);
  }

  test('exports and restores lightweight backup without videos', () async {
    final sample = await populateSampleData();
    final zipFile = await sourceBackup.exportBackupZip(
      outputDirectory: tempExportDir,
      includeVideos: false,
    );

    final preview = await targetBackup.inspectBackupZip(zipFile);
    expect(preview.includesVideos, isFalse);
    expect(preview.videoCount, 0);
    expect(preview.choreographyCount, 1);
    expect(preview.kttMonthCount, 1);

    // Put an old video file in target storage to ensure cleanup happens.
    final staleVideo = File(p.join(targetMediaDir.path, 'videos', 'old.mp4'));
    await staleVideo.parent.create(recursive: true);
    await staleVideo.writeAsBytes([1, 2, 3]);

    final result = await targetBackup.restoreBackupZip(zipFile);
    expect(result.restoredVideoCount, 0);
    expect(result.choreographyCount, 1);
    expect(result.kttMonthCount, 1);
    expect(await staleVideo.exists(), isFalse);

    final restoredSteps = await targetDb.select(targetDb.danceSteps).get();
    expect(restoredSteps.length, initialStepSeeds.length);
    expect(restoredSteps.any((s) => s.name == sample.step.name), isTrue);
    expect(await targetDb.select(targetDb.stepVideos).get(), isEmpty);

    // Re-running seeding must NOT resurrect the deleted seeded step.
    await seedInitialSteps(targetDb);
    final afterReseed = await targetDb.select(targetDb.danceSteps).get();
    expect(afterReseed.length, restoredSteps.length);

    final restoredChoreoSteps = await ChoreoRepository(
      targetDb,
    ).watchChoreographySteps(sample.choreo.id).first;
    expect(restoredChoreoSteps, hasLength(2));

    final restoredMonths = await KttRepository(targetDb).watchAllMonths().first;
    expect(restoredMonths.single.basePricePln, 180);
    expect(restoredMonths.single.checkIns, 1);
    expect(restoredMonths.single.isPaid, isTrue);
  });

  test('exports and restores full backup including video files', () async {
    final sample = await populateSampleData();
    final zipFile = await sourceBackup.exportBackupZip(
      outputDirectory: tempExportDir,
      includeVideos: true,
    );

    final preview = await targetBackup.inspectBackupZip(zipFile);
    expect(preview.includesVideos, isTrue);
    expect(preview.videoCount, 2);
    expect(preview.missingVideoFiles, 0);

    final result = await targetBackup.restoreBackupZip(zipFile);
    expect(result.restoredVideoCount, 2);
    expect(result.skippedVideoCount, 0);

    final restoredVideos = await targetDb.select(targetDb.stepVideos).get();
    expect(restoredVideos, hasLength(1));
    expect(restoredVideos.single.relativePath, sample.video.relativePath);

    final restoredChoreo =
        (await targetDb.select(targetDb.choreographies).get()).single;
    expect(restoredChoreo.notesPlainText, 'Cue music on 4');
    final restoredChoreoVideos = await targetDb
        .select(targetDb.choreographyVideos)
        .get();
    expect(restoredChoreoVideos, hasLength(1));
    final restoredChoreoFile = await targetVideoStorage.resolveFile(
      restoredChoreoVideos.single.relativePath,
    );
    expect(await restoredChoreoFile.readAsBytes(), [99, 88, 77]);

    final restoredFile = await targetVideoStorage.resolveFile(
      restoredVideos.single.relativePath,
    );
    expect(await restoredFile.exists(), isTrue);
    expect(await restoredFile.readAsBytes(), [10, 20, 30, 40, 50]);
  });

  test(
    'rejects invalid backup archives without modifying existing data',
    () async {
      final beforeCount =
          (await targetDb.select(targetDb.danceSteps).get()).length;

      final corruptFile = File(p.join(tempExportDir.path, 'corrupt.zip'));
      await corruptFile.writeAsBytes([0, 1, 2, 3]);
      await expectLater(
        targetBackup.inspectBackupZip(corruptFile),
        throwsFormatException,
      );

      final badVersionManifest = jsonEncode({
        'formatVersion': 999,
        'app': 'want2dance',
        'includesVideos': false,
        'data': <String, dynamic>{},
      });
      final badArchive = Archive()
        ..addFile(
          ArchiveFile(
            'backup.json',
            badVersionManifest.length,
            utf8.encode(badVersionManifest),
          ),
        );
      final badVersionFile = File(p.join(tempExportDir.path, 'bad_ver.zip'));
      await badVersionFile.writeAsBytes(ZipEncoder().encode(badArchive));
      await expectLater(
        targetBackup.restoreBackupZip(badVersionFile),
        throwsFormatException,
      );

      final afterCount =
          (await targetDb.select(targetDb.danceSteps).get()).length;
      expect(afterCount, beforeCount);
    },
  );
}
