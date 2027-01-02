import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kotobatrainer/data/database/app_database.dart';
import 'package:kotobatrainer/data/repositories/item_progress_repository.dart';
import 'package:kotobatrainer/data/models/item_progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late SharedPreferences prefs;
  late ItemProgressRepository repository;

  setUpAll(() async {
    // Setup SharedPreferences mock
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();

    // In-memory database untuk testing
    database = AppDatabase.memory();
  });

  tearDownAll(() async {
    await database.close();
  });

  setUp(() async {
    // Clear database dan prefs sebelum setiap test
    await database.delete(database.itemProgressTable).go();
    await prefs.clear();

    repository = ItemProgressRepository(db: database, prefs: prefs);
  });

  group('ItemProgressRepository', () {
    test('initialize() tanpa data lama tidak error', () async {
      await repository.initialize();
      expect(repository.isInitialized, isTrue);
      expect(repository.migrationError, isNull);
    });

    test('migrasi dari SharedPreferences: favorit + salah count', () async {
      // Setup data lama
      await prefs.setStringList('progress_favorit_keys', ['1:がくせい:gakusei', '1:せんせい:sensei']);
      await prefs.setString('progress_jumlah_salah', '{"1:がくせい:gakusei": 3, "1:ほん:hon": 1}');

      await repository.initialize();

      expect(repository.isInitialized, isTrue);
      expect(repository.migrationError, isNull);

      // Cek item favorit
      final fav1 = await repository.getProgress('1:がくせい:gakusei');
      expect(fav1, isNotNull);
      expect(fav1!.isFavorite, isTrue);
      expect(fav1.legacyErrorCount, 3);
      expect(fav1.nomorBab, 1);

      // Cek item hanya salah (bukan favorit)
      final salah1 = await repository.getProgress('1:ほん:hon');
      expect(salah1, isNotNull);
      expect(salah1!.isFavorite, isFalse);
      expect(salah1.legacyErrorCount, 1);

      // Cek item favorit tanpa salah count
      final fav2 = await repository.getProgress('1:せんせい:sensei');
      expect(fav2, isNotNull);
      expect(fav2!.isFavorite, isTrue);
      expect(fav2.legacyErrorCount, 0);
    });

    test('migrasi idempotent: jalankan 2x tidak duplikat', () async {
      await prefs.setStringList('progress_favorit_keys', ['1:がくせい:gakusei']);
      await prefs.setString('progress_jumlah_salah', '{"1:がくせい:gakusei": 2}');

      await repository.initialize();
      await repository.forceRemigrate(); // migrasi dijalankan ulang

      final all = await repository.getAllProgress();
      expect(all.length, 1);
      expect(all.first.legacyErrorCount, 2);
    });

    test('migrasi itemId format tidak valid dilewati', () async {
      await prefs.setStringList('progress_favorit_keys', ['invalid-format', '1:がくせい:gakusei']);
      await prefs.setString('progress_jumlah_salah', '{"invalid-format": 5, "1:がくせい:gakusei": 1}');

      await repository.initialize();

      final all = await repository.getAllProgress();
      expect(all.length, 1);
      expect(all.first.itemId, '1:がくせい:gakusei');
    });

    test('getProgress untuk item yang tidak ada return null', () async {
      await repository.initialize();
      final result = await repository.getProgress('999:not:exist');
      expect(result, isNull);
    });

    test('upsertProgress create baru', () async {
      await repository.initialize();

      final progress = ItemProgress(
        itemId: '2:新しい:atarashii',
        nomorBab: 2,
        status: LearningStatus.belajar,
        reviewCount: 5,
        correctCount: 4,
      );

      await repository.upsertProgress(progress);

      final retrieved = await repository.getProgress('2:新しい:atarashii');
      expect(retrieved, isNotNull);
      expect(retrieved!.reviewCount, 5);
      expect(retrieved.correctCount, 4);
      expect(retrieved.status, LearningStatus.belajar);
    });

    test('upsertProgress update existing', () async {
      await repository.initialize();

      // Insert awal
      await repository.upsertProgress(ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        reviewCount: 10,
      ));

      // Update
      await repository.upsertProgress(ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        reviewCount: 15,
        correctCount: 12,
      ));

      final retrieved = await repository.getProgress('1:test:test');
      expect(retrieved!.reviewCount, 15);
      expect(retrieved.correctCount, 12);
    });

    test('toggleFavorite berfungsi', () async {
      await repository.initialize();
      await repository.upsertProgress(ItemProgress(
        itemId: '1:fav:test',
        nomorBab: 1,
        isFavorite: false,
      ));

      await repository.toggleFavorite('1:fav:test');
      var p = await repository.getProgress('1:fav:test');
      expect(p!.isFavorite, isTrue);

      await repository.toggleFavorite('1:fav:test');
      p = await repository.getProgress('1:fav:test');
      expect(p!.isFavorite, isFalse);
    });

    test('deleteProgress menghapus item', () async {
      await repository.initialize();
      await repository.upsertProgress(ItemProgress(
        itemId: '1:delete:me',
        nomorBab: 1,
      ));

      await repository.deleteProgress('1:delete:me');
      final result = await repository.getProgress('1:delete:me');
      expect(result, isNull);
    });

    test('deleteChapterProgress hapus semua item bab', () async {
      await repository.initialize();
      await repository.upsertProgress(ItemProgress(itemId: '1:a:a', nomorBab: 1));
      await repository.upsertProgress(ItemProgress(itemId: '1:b:b', nomorBab: 1));
      await repository.upsertProgress(ItemProgress(itemId: '2:c:c', nomorBab: 2));

      await repository.deleteChapterProgress(1);

      final all = await repository.getAllProgress();
      expect(all.length, 1);
      expect(all.first.nomorBab, 2);
    });

    test('getDueItems return item dengan nextReviewDue <= now', () async {
      await repository.initialize();
      final now = DateTime.now().millisecondsSinceEpoch;

      // Item due
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:due:now'),
        nomorBab: Value(1),
        nextReviewDue: Value(now - 1000),
      ));

      // Item belum due
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:not:due'),
        nomorBab: Value(1),
        nextReviewDue: Value(now + 86400000), // besok
      ));

      final due = await repository.getDueItems();
      expect(due.length, 1);
      expect(due.first.itemId, '1:due:now');
    });

    test('getWeakItems return status == lemah (2)', () async {
      await repository.initialize();
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:weak:one'),
        nomorBab: Value(1),
        status: Value(2), // lemah
      ));
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:normal:one'),
        nomorBab: Value(1),
        status: Value(1), // belajar
      ));

      final weak = await repository.getWeakItems();
      expect(weak.length, 1);
      expect(weak.first.itemId, '1:weak:one');
    });

    test('getFavoriteItems return isFavorite == 1', () async {
      await repository.initialize();
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:fav:one'),
        nomorBab: Value(1),
        isFavorite: Value(1),
      ));
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:not:fav'),
        nomorBab: Value(1),
        isFavorite: Value(0),
      ));

      final fav = await repository.getFavoriteItems();
      expect(fav.length, 1);
      expect(fav.first.itemId, '1:fav:one');
    });

    test('countByStatus return map status -> count', () async {
      await repository.initialize();
      final items = [
        ItemProgressTableCompanion(itemId: Value('1:a:a'), nomorBab: Value(1), status: Value(0)),
        ItemProgressTableCompanion(itemId: Value('1:b:b'), nomorBab: Value(1), status: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:c:c'), nomorBab: Value(1), status: Value(1)),
        ItemProgressTableCompanion(itemId: Value('1:d:d'), nomorBab: Value(1), status: Value(4)),
      ];
      for (final item in items) {
        await database.into(database.itemProgressTable).insert(item);
      }

      final counts = await repository.countByStatus();
      expect(counts[LearningStatus.baru], 1);
      expect(counts[LearningStatus.belajar], 2);
      expect(counts[LearningStatus.dikuasai], 1);
    });
  });

  group('ItemProgress model', () {
    test('accuracy calculation', () {
      final p = ItemProgress(itemId: '1:test:test', nomorBab: 1, reviewCount: 10, correctCount: 7);
      expect(p.accuracy, closeTo(0.7, 0.001));
    });

    test('accuracy zero when no reviews', () {
      final p = ItemProgress(itemId: '1:test:test', nomorBab: 1);
      expect(p.accuracy, 0.0);
    });

    test('recognitionAccuracy separate from recall', () {
      final p = ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        recognitionCorrect: 8,
        recognitionTotal: 10,
        recallCorrect: 3,
        recallTotal: 10,
      );
      expect(p.recognitionAccuracy, closeTo(0.8, 0.001));
      expect(p.recallAccuracy, closeTo(0.3, 0.001));
    });

    test('isDue true when nextReviewDue is past', () {
      final p = ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        nextReviewDue: DateTime.now().subtract(const Duration(hours: 1)),
      );
      expect(p.isDue, isTrue);
    });

    test('isDue false when nextReviewDue is future', () {
      final p = ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        nextReviewDue: DateTime.now().add(const Duration(days: 1)),
      );
      expect(p.isDue, isFalse);
    });

    test('isDue true when nextReviewDue is null', () {
      final p = ItemProgress(itemId: '1:test:test', nomorBab: 1, nextReviewDue: null);
      expect(p.isDue, isTrue);
    });

    test('copyWith preserves unchanged fields', () {
      final p1 = ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        reviewCount: 5,
        easeFactor: 2.3,
      );
      final p2 = p1.copyWith(reviewCount: 6);
      expect(p2.reviewCount, 6);
      expect(p2.easeFactor, 2.3);
      expect(p2.itemId, p1.itemId);
    });

    test('toCompanion includes all fields', () {
      final p = ItemProgress(
        itemId: '1:test:test',
        nomorBab: 1,
        status: LearningStatus.review,
        reviewCount: 10,
        correctCount: 8,
        easeFactor: 2.4,
        intervalDays: 3,
        lastReviewed: DateTime(2024, 1, 15),
        nextReviewDue: DateTime(2024, 1, 18),
        isFavorite: true,
        legacyErrorCount: 2,
      );
      final c = p.toCompanion();
      expect(c.itemId.value, '1:test:test');
      expect(c.status.value, 3);
      expect(c.easeFactor.value, 2.4);
      expect(c.intervalDays.value, 3);
      expect(c.isFavorite.value, 1);
      expect(c.legacyErrorCount.value, 2);
      expect(c.lastReviewed.present, isTrue);
      expect(c.nextReviewDue.present, isTrue);
    });
  });
}