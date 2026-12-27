import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/database/seed_steps.dart';
import 'package:want2dance/core/media/video_storage_service.dart';
import 'package:want2dance/core/models/dance_style.dart';
import 'package:want2dance/features/choreo/data/choreo_repository.dart';
import 'package:want2dance/features/ktt/data/ktt_repository.dart';
import 'package:want2dance/features/steps/data/steps_repository.dart';

void main() {
  late AppDatabase db;
  late KttRepository kttRepo;
  late StepsRepository stepsRepo;
  late ChoreoRepository choreoRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    kttRepo = KttRepository(db);
    stepsRepo = StepsRepository(db);
    choreoRepo = ChoreoRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase & seeding', () {
    test(
      'enables foreign keys, seeds all 10 dances once, and respects deletions',
      () async {
        final result = await db.customSelect('PRAGMA foreign_keys').getSingle();
        expect(result.read<int>('foreign_keys'), 1);

        final initialSteps = await db.select(db.danceSteps).get();
        expect(initialSteps.length, initialStepSeeds.length);
        for (final style in DanceStyle.values) {
          expect(
            initialSteps.where((s) => s.danceStyle == style),
            isNotEmpty,
            reason: 'Expected seeded steps for ${style.name}',
          );
        }
        expect(initialSteps.every((s) => s.isSeeded), isTrue);

        // Delete one seeded step and re-run seeding: must not re-insert it.
        final removed = initialSteps.first;
        await stepsRepo.deleteStep(removed.id);
        await seedInitialSteps(db);

        final afterReseed = await db.select(db.danceSteps).get();
        expect(afterReseed.length, initialSteps.length - 1);
        expect(afterReseed.any((s) => s.id == removed.id), isFalse);
      },
    );

    test('enforces KttMonths CHECK constraints at SQLite level', () async {
      final now = DateTime.now().millisecondsSinceEpoch;

      expect(
        () => db
            .into(db.kttMonths)
            .insert(
              KttMonthsCompanion.insert(
                yearMonth: '2026-01',
                basePricePln: 9,
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );

      expect(
        () => db
            .into(db.kttMonths)
            .insert(
              KttMonthsCompanion.insert(
                yearMonth: '2026-02',
                basePricePln: 501,
                updatedAt: now,
              ),
            ),
        throwsA(isA<SqliteException>()),
      );

      expect(
        () => db.customStatement(
          "INSERT INTO ktt_months (year_month, base_price_pln, check_ins, is_paid, updated_at) "
          "VALUES ('2026-03', 200, -1, 0, $now)",
        ),
        throwsA(isA<SqliteException>()),
      );
    });
  });

  group('KttRepository', () {
    test('formats year-month and calculates payable amount with 0 floor', () {
      expect(KttRepository.formatYearMonth(DateTime(2026, 3, 15)), '2026-03');
      expect(
        KttRepository.calculateAmountPayable(basePricePln: 200, checkIns: 0),
        200,
      );
      expect(
        KttRepository.calculateAmountPayable(basePricePln: 200, checkIns: 5),
        150,
      );
      expect(
        KttRepository.calculateDiscount(basePricePln: 200, checkIns: 25),
        200,
      );
      expect(
        KttRepository.calculateDiscount(basePricePln: 170, checkIns: 5),
        50,
      );
      expect(
        KttRepository.calculateAmountPayable(basePricePln: 200, checkIns: 25),
        0,
      );
      expect(
        KttRepository.calculateAmountPayable(basePricePln: 50, checkIns: 10),
        0,
      );
    });

    test(
      'creates months with default price and propagates updated default only to future months',
      () async {
        final jan = await kttRepo.ensureMonth('2026-01');
        final feb = await kttRepo.ensureMonth('2026-02');
        expect(jan.basePricePln, KttRepository.defaultBasePricePln);
        expect(feb.basePricePln, KttRepository.defaultBasePricePln);

        final updatedFeb = await kttRepo.updateBasePrice(
          monthId: feb.id,
          basePricePln: 240,
        );
        expect(updatedFeb.basePricePln, 240);
        expect(await kttRepo.getDefaultBasePricePln(), 240);

        final mar = await kttRepo.ensureMonth('2026-03');
        expect(mar.basePricePln, 240);

        final all = await kttRepo.watchAllMonths().first;
        expect(all.map((m) => m.yearMonth).toList(), [
          '2026-03',
          '2026-02',
          '2026-01',
        ]);
        expect(all.last.basePricePln, KttRepository.defaultBasePricePln);
      },
    );

    test('validates base price bounds and clamps check-ins at 0', () async {
      final month = await kttRepo.ensureMonth('2026-04');

      expect(() => kttRepo.setDefaultBasePricePln(5), throwsArgumentError);
      expect(
        () => kttRepo.updateBasePrice(monthId: month.id, basePricePln: 600),
        throwsArgumentError,
      );

      final decrementedAtZero = await kttRepo.decrementCheckIns(month.id);
      expect(decrementedAtZero.checkIns, 0);

      final inc1 = await kttRepo.incrementCheckIns(month.id);
      final inc2 = await kttRepo.incrementCheckIns(month.id);
      expect(inc1.checkIns, 1);
      expect(inc2.checkIns, 2);

      final dec = await kttRepo.decrementCheckIns(month.id);
      expect(dec.checkIns, 1);
    });

    test('locks edits while paid and unlocks when reopened', () async {
      final month = await kttRepo.ensureMonth('2026-05');
      final paid = await kttRepo.setPaidStatus(monthId: month.id, isPaid: true);
      expect(paid.isPaid, isTrue);
      expect(paid.paidAt, isNotNull);

      expect(() => kttRepo.incrementCheckIns(month.id), throwsStateError);
      expect(() => kttRepo.decrementCheckIns(month.id), throwsStateError);
      expect(
        () => kttRepo.updateBasePrice(monthId: month.id, basePricePln: 180),
        throwsStateError,
      );

      final unpaid = await kttRepo.setPaidStatus(
        monthId: month.id,
        isPaid: false,
      );
      expect(unpaid.isPaid, isFalse);
      expect(unpaid.paidAt, isNull);

      final inc = await kttRepo.incrementCheckIns(month.id);
      expect(inc.checkIns, 1);
    });
  });

  group('StepsRepository', () {
    test(
      'supports CRUD and case-insensitive search including Polish diacritics',
      () async {
        final step = await stepsRepo.createStep(
          name: 'Łączenie podstawowe',
          danceStyle: DanceStyle.samba,
          notesPlainText: 'Praca bioder i równowaga',
        );
        await stepsRepo.createStep(
          name: 'Botafogo',
          danceStyle: DanceStyle.samba,
          notesPlainText: 'Kierunek ukośny',
        );
        await stepsRepo.createStep(
          name: 'Natural Turn',
          danceStyle: DanceStyle.waltze,
        );

        final byName = await stepsRepo
            .watchStepsByStyle(DanceStyle.samba, query: 'łączenie')
            .first;
        expect(byName.map((s) => s.id), [step.id]);

        final byNotes = await stepsRepo
            .watchStepsByStyle(DanceStyle.samba, query: 'RÓWNOWAGA')
            .first;
        expect(byNotes.map((s) => s.id), [step.id]);

        final updated = await stepsRepo.updateStep(
          id: step.id,
          name: 'Łączenie zaawansowane',
          iconKey: 'footwork',
        );
        expect(updated.name, 'Łączenie zaawansowane');
        expect(updated.iconKey, 'footwork');

        final cleared = await stepsRepo.updateStep(
          id: step.id,
          clearIconKey: true,
        );
        expect(cleared.iconKey, isNull);
      },
    );

    test(
      'tracks usages, manages videos, and cascades step deletion returning paths',
      () async {
        final step = await stepsRepo.createStep(
          name: 'Whisk',
          danceStyle: DanceStyle.samba,
        );
        final choreo = await choreoRepo.createChoreography(
          name: 'Open Samba',
          danceStyle: DanceStyle.samba,
        );

        await choreoRepo.addStepToChoreography(
          choreographyId: choreo.id,
          stepId: step.id,
        );
        await choreoRepo.addStepToChoreography(
          choreographyId: choreo.id,
          stepId: step.id,
        );

        final usages = await stepsRepo.getChoreographyUsages(step.id);
        expect(usages, hasLength(1));
        expect(usages.single.choreographyId, choreo.id);
        expect(usages.single.occurrenceCount, 2);

        final v1 = await stepsRepo.addVideo(
          stepId: step.id,
          relativePath: 'videos/v1.mp4',
          originalName: 'v1.mp4',
        );
        final renamedV1 = await stepsRepo.renameVideo(
          videoId: v1.id,
          name: 'Z zajęć — wolne tempo',
        );
        expect(renamedV1.originalName, 'Z zajęć — wolne tempo');
        await stepsRepo.addVideo(
          stepId: step.id,
          relativePath: 'videos/v2.mp4',
          originalName: 'v2.mp4',
        );

        final deletedVideoPath = await stepsRepo.deleteVideo(v1.id);
        expect(deletedVideoPath, 'videos/v1.mp4');

        final remainingPaths = await stepsRepo.deleteStep(step.id);
        expect(remainingPaths, ['videos/v2.mp4']);

        expect(await stepsRepo.watchStepById(step.id).first, isNull);
        expect(await stepsRepo.watchVideosForStep(step.id).first, isEmpty);
        expect(
          await choreoRepo.watchChoreographySteps(choreo.id).first,
          isEmpty,
        );
      },
    );
  });

  group('ChoreoRepository', () {
    test('orders, renames, reorders, and deletes choreographies', () async {
      final c1 = await choreoRepo.createChoreography(
        name: 'First',
        danceStyle: DanceStyle.chaCha,
      );
      final c2 = await choreoRepo.createChoreography(
        name: 'Second',
        danceStyle: DanceStyle.chaCha,
      );
      expect(c1.sortOrder, 0);
      expect(c2.sortOrder, 1);

      await choreoRepo.renameChoreography(id: c1.id, name: 'First Renamed');
      await choreoRepo.reorderChoreographies([c2.id, c1.id]);

      final list = await choreoRepo
          .watchChoreographiesByStyle(DanceStyle.chaCha)
          .first;
      expect(list.map((c) => c.name).toList(), ['Second', 'First Renamed']);

      await choreoRepo.deleteChoreography(c2.id);
      final afterDelete = await choreoRepo
          .watchChoreographiesByStyle(DanceStyle.chaCha)
          .first;
      expect(afterDelete.map((c) => c.id), [c1.id]);
    });

    test(
      'stores choreography notes and videos and cascades delete returning paths',
      () async {
        final choreo = await choreoRepo.createChoreography(
          name: 'Showcase Samba',
          danceStyle: DanceStyle.samba,
        );

        final updated = await choreoRepo.updateChoreographyNotes(
          id: choreo.id,
          notesJson: '[{"insert":"Start on beat 1\\n"}]',
          notesPlainText: 'Start on beat 1',
        );
        expect(updated.notesPlainText, 'Start on beat 1');

        final v1 = await choreoRepo.addVideo(
          choreographyId: choreo.id,
          relativePath: 'videos/choreo_1.mp4',
          originalName: 'choreo_1.mp4',
        );
        final renamedV1 = await choreoRepo.renameVideo(
          videoId: v1.id,
          name: 'Cały układ z muzyką',
        );
        expect(renamedV1.originalName, 'Cały układ z muzyką');
        await choreoRepo.addVideo(
          choreographyId: choreo.id,
          relativePath: 'videos/choreo_2.mp4',
          originalName: 'choreo_2.mp4',
        );

        final deletedSingle = await choreoRepo.deleteVideo(v1.id);
        expect(deletedSingle, 'videos/choreo_1.mp4');

        final remainingPaths = await choreoRepo.deleteChoreography(choreo.id);
        expect(remainingPaths, ['videos/choreo_2.mp4']);
        expect(await choreoRepo.watchChoreographyById(choreo.id).first, isNull);
        expect(
          await choreoRepo.watchVideosForChoreography(choreo.id).first,
          isEmpty,
        );
      },
    );

    test(
      'allows duplicate steps, enforces matching style, re-indexes on remove, and reorders',
      () async {
        final choreo = await choreoRepo.createChoreography(
          name: 'Tango Routine',
          danceStyle: DanceStyle.tango,
        );
        final walk = await stepsRepo.createStep(
          name: 'Walk',
          danceStyle: DanceStyle.tango,
        );
        final link = await stepsRepo.createStep(
          name: 'Link',
          danceStyle: DanceStyle.tango,
        );
        final wrongStyleStep = await stepsRepo.createStep(
          name: 'Alemana',
          danceStyle: DanceStyle.rumba,
        );

        expect(
          () => choreoRepo.addStepToChoreography(
            choreographyId: choreo.id,
            stepId: wrongStyleStep.id,
          ),
          throwsArgumentError,
        );

        final e0 = await choreoRepo.addStepToChoreography(
          choreographyId: choreo.id,
          stepId: walk.id,
        );
        final e1 = await choreoRepo.addStepToChoreography(
          choreographyId: choreo.id,
          stepId: link.id,
        );
        final e2 = await choreoRepo.addStepToChoreography(
          choreographyId: choreo.id,
          stepId: walk.id,
        );

        await choreoRepo.removeChoreographyStep(e1.id);
        final afterRemove = await choreoRepo
            .watchChoreographySteps(choreo.id)
            .first;
        expect(afterRemove.map((e) => e.entryId).toList(), [e0.id, e2.id]);
        expect(afterRemove.map((e) => e.position).toList(), [0, 1]);

        await choreoRepo.reorderChoreographySteps(
          choreographyId: choreo.id,
          orderedEntryIds: [e2.id, e0.id],
        );
        final afterReorder = await choreoRepo
            .watchChoreographySteps(choreo.id)
            .first;
        expect(afterReorder.map((e) => e.entryId).toList(), [e2.id, e0.id]);
        expect(afterReorder.map((e) => e.position).toList(), [0, 1]);

        expect(
          () => choreoRepo.reorderChoreographySteps(
            choreographyId: choreo.id,
            orderedEntryIds: [e0.id],
          ),
          throwsArgumentError,
        );
      },
    );
  });

  group('VideoStorageService', () {
    late Directory tempDir;
    late VideoStorageService service;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('want2dance_video_test_');
      service = VideoStorageService(baseDirectoryProvider: () async => tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'imports, resolves, deletes safely, and cleans up orphan files',
      () async {
        final sourceFile = File(p.join(tempDir.path, 'picked_clip.MOV'));
        await sourceFile.writeAsBytes([1, 2, 3, 4, 5]);

        final imported = await service.importVideo(sourceFile.path);
        expect(imported.relativePath, startsWith('videos/'));
        expect(imported.relativePath, endsWith('.mov'));
        expect(imported.originalName, 'picked_clip.MOV');
        expect(imported.sizeBytes, 5);

        final resolved = await service.resolveFile(imported.relativePath);
        expect(await resolved.exists(), isTrue);
        expect(await resolved.readAsBytes(), [1, 2, 3, 4, 5]);

        expect(() => service.resolveFile('../escape.mp4'), throwsArgumentError);

        final orphan = File(p.join(tempDir.path, 'videos', 'orphan.mp4'));
        await orphan.writeAsBytes([9, 9]);

        final removedCount = await service.cleanupOrphanFiles({
          imported.relativePath,
        });
        expect(removedCount, 1);
        expect(await orphan.exists(), isFalse);
        expect(await resolved.exists(), isTrue);

        await service.deleteVideoFile(imported.relativePath);
        expect(await resolved.exists(), isFalse);

        // Deleting an already-missing file should not throw.
        await service.deleteVideoFile(imported.relativePath);
      },
    );
  });
}
