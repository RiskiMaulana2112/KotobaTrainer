import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:kotobatrainer/data/database/app_database.dart';
import 'package:kotobatrainer/data/models/item_progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUpAll(() {
    database = AppDatabase.memory();
  });

  tearDownAll(() async {
    await database.close();
  });

  setUp(() async {
    await database.delete(database.itemProgressTable).go();
  });

  group('AppDatabase', () {
    test('schema version is 1', () {
      expect(database.schemaVersion, 1);
    });

    test('insert and get item progress', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:test:test'),
        nomorBab: Value(1),
        status: Value(1),
        reviewCount: Value(5),
        correctCount: Value(4),
        easeFactor: Value(2.5),
        intervalDays: Value(3),
        nextReviewDue: Value(now + 86400000),
        isFavorite: Value(1),
        legacyErrorCount: Value(2),
        createdAt: Value(now),
        updatedAt: Value(now),
      ));

      final result = await database.getItemProgress('1:test:test');
      expect(result, isNotNull);
      expect(result!.itemId, '1:test:test');
      expect(result.nomorBab, 1);
      expect(result.status, 1);
      expect(result.reviewCount, 5);
      expect(result.correctCount, 4);
      expect(result.easeFactor, 2.5);
      expect(result.intervalDays, 3);
      expect(result.isFavorite, 1);
      expect(result.legacyErrorCount, 2);
    });

    test('upsert updates existing', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:upsert:test'),
        nomorBab: Value(1),
        reviewCount: Value(10),
        createdAt: Value(now),
        updatedAt: Value(now),
      ));

      await database.upsertItemProgress(ItemProgressTableCompanion(
        itemId: Value('1:upsert:test'),
        nomorBab: Value(1),
        reviewCount: Value(15),
        correctCount: Value(12),
        updatedAt: Value(now + 1000),
      ));

      final result = await database.getItemProgress('1:upsert:test');
      expect(result!.reviewCount, 15);
      expect(result.correctCount, 12);
    });

    test('getDueItems returns correct items', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final items = [
        ItemProgressTableCompanion(
          itemId: Value('1:due:1'),
          nomorBab: Value(1),
          nextReviewDue: Value(now - 1000),
        ),
        ItemProgressTableCompanion(
          itemId: Value('1:due:2'),
          nomorBab: Value(1),
          nextReviewDue: Value(now),
        ),
        ItemProgressTableCompanion(
          itemId: Value('1:notdue:1'),
          nomorBab: Value(1),
          nextReviewDue: Value(now + 86400000),
        ),
        ItemProgressTableCompanion(
          itemId: Value('1:null:due'),
          nomorBab: Value(1),
          nextReviewDue: Value.absent(),
        ),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final due = await database.getDueItems();
      expect(due.length, 2);
      expect(due.map((e) => e.itemId).toSet(), {'1:due:1', '1:due:2'});
    });

    test('getWeakItems returns status 2', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:weak:1'), nomorBab: Value(1), status: Value(2)),
        ItemProgressTableCompanion(itemId: Value('1:weak:2'), nomorBab: Value(1), status: Value(2)),
        ItemProgressTableCompanion(itemId: Value('1:normal:1'), nomorBab: Value(1), status: Value(1)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final weak = await database.getWeakItems();
      expect(weak.length, 2);
    });

    test('getFavoriteItems returns isFavorite 1', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:fav:1'), nomorBab: Value(1), isFavorite: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:fav:2'), nomorBab: Value(1), isFavorite: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:notfav:1'), nomorBab: Value(1), isFavorite: Value(0)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final fav = await database.getFavoriteItems();
      expect(fav.length, 2);
    });

    test('getLegacyErrorItems returns legacyErrorCount > 0', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:err:1'), nomorBab: Value(1), legacyErrorCount: Value(5)),
        ItemProgressTableCompanion(itemId: Value('1:err:2'), nomorBab: Value(1), legacyErrorCount: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:noerr:1'), nomorBab: Value(1), legacyErrorCount: Value(0)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final err = await database.getLegacyErrorItems();
      expect(err.length, 2);
      expect(err.first.legacyErrorCount, 5); // ordered desc
    });

    test('getItemsByChapter filters correctly', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:a:a'), nomorBab: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:b:b'), nomorBab: Value(1)),
        ItemProgressTableCompanion(itemId: Value('2:c:c'), nomorBab: Value(2)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final ch1 = await database.getItemsByChapter(1);
      expect(ch1.length, 2);
      final ch2 = await database.getItemsByChapter(2);
      expect(ch2.length, 1);
    });

    test('deleteItemProgress removes single item', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:del:1'), nomorBab: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:del:2'), nomorBab: Value(1)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      await database.deleteItemProgress('1:del:1');
      final remaining = await database.getAllItemProgress();
      expect(remaining.length, 1);
      expect(remaining.first.itemId, '1:del:2');
    });

    test('deleteChapterProgress removes all items in chapter', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:a:a'), nomorBab: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:b:b'), nomorBab: Value(1)),
        ItemProgressTableCompanion(itemId: Value('2:c:c'), nomorBab: Value(2)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      await database.deleteChapterProgress(1);
      final remaining = await database.getAllItemProgress();
      expect(remaining.length, 1);
      expect(remaining.first.nomorBab, 2);
    });

    test('countItems returns total', () async {
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:a:a'), nomorBab: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:b:b'), nomorBab: Value(1)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final count = await database.countItems();
      expect(count, 2);
    });

    test('ItemProgress.fromTable maps all fields correctly', () async {
      final now = DateTime.now().millisecondsSinceEpoch;
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:map:test'),
        nomorBab: Value(3),
        status: Value(3), // review
        reviewCount: Value(20),
        correctCount: Value(18),
        recognitionCorrect: Value(10),
        recognitionTotal: Value(12),
        recallCorrect: Value(8),
        recallTotal: Value(12),
        listeningCorrect: Value(5),
        listeningTotal: Value(6),
        contextualCorrect: Value(3),
        contextualTotal: Value(4),
        easeFactor: Value(2.6),
        intervalDays: Value(7),
        lastReviewed: Value(now - 86400000),
        nextReviewDue: Value(now + 86400000),
        isFavorite: Value(1),
        legacyErrorCount: Value(4),
        createdAt: Value(now - 172800000),
        updatedAt: Value(now),
      ));

      final row = await database.getItemProgress('1:map:test');
      expect(row, isNotNull);
      final progress = ItemProgress.fromTable(row!);

      expect(progress.itemId, '1:map:test');
      expect(progress.nomorBab, 3);
      expect(progress.status, LearningStatus.review);
      expect(progress.reviewCount, 20);
      expect(progress.correctCount, 18);
      expect(progress.recognitionCorrect, 10);
      expect(progress.recognitionTotal, 12);
      expect(progress.recallCorrect, 8);
      expect(progress.recallTotal, 12);
      expect(progress.listeningCorrect, 5);
      expect(progress.listeningTotal, 6);
      expect(progress.contextualCorrect, 3);
      expect(progress.contextualTotal, 4);
      expect(progress.easeFactor, 2.6);
      expect(progress.intervalDays, 7);
      expect(progress.lastReviewed, isNotNull);
      expect(progress.nextReviewDue, isNotNull);
      expect(progress.isFavorite, isTrue);
      expect(progress.legacyErrorCount, 4);
    });
  });
}