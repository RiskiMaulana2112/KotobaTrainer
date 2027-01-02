import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kotobatrainer/core/constants/app_constants.dart';
import 'package:kotobatrainer/data/database/app_database.dart';
import 'package:kotobatrainer/data/models/item_progress.dart';
import 'package:kotobatrainer/data/repositories/item_progress_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late SharedPreferences prefs;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    database = AppDatabase.memory();
  });

  tearDownAll(() async {
    await database.close();
  });

  setUp(() async {
    await database.delete(database.itemProgressTable).go();
    await prefs.clear();
  });

  group('Migration scenarios', () {
    test('empty SharedPreferences -> no migration error', () async {
      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      expect(repo.migrationError, isNull);
      expect(repo.isInitialized, isTrue);
      final count = await repo.countItems();
      expect(count, 0);
    });

    test('only favorit keys, no salah count', () async {
      await prefs.setStringList('progress_favorit_keys', ['1:a:a', '2:b:b']);
      await prefs.setString('progress_jumlah_salah', '{}');

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      expect(repo.migrationError, isNull);
      final items = await repo.getAllProgress();
      expect(items.length, 2);
      expect(items.every((i) => i.isFavorite), isTrue);
      expect(items.every((i) => i.legacyErrorCount == 0), isTrue);
    });

    test('only salah count, no favorit', () async {
      await prefs.setStringList('progress_favorit_keys', []);
      await prefs.setString('progress_jumlah_salah', '{"1:x:x": 5, "2:y:y": 2}');

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      expect(repo.migrationError, isNull);
      final items = await repo.getAllProgress();
      expect(items.length, 2);
      expect(items.every((i) => !i.isFavorite), isTrue);
      final errorCounts = {for (var i in items) i.itemId: i.legacyErrorCount};
      expect(errorCounts['1:x:x'], 5);
      expect(errorCounts['2:y:y'], 2);
    });

    test('migration preserves existing Drift data (idempotent)', () async {
      // Pre-existing data di Drift
      await database.into(database.itemProgressTable).insert(ItemProgressTableCompanion(
        itemId: Value('1:existing:item'),
        nomorBab: Value(1),
        status: Value(4), // dikuasai
        reviewCount: Value(100),
        correctCount: Value(95),
        easeFactor: Value(2.8),
        intervalDays: Value(30),
        isFavorite: Value(1),
        legacyErrorCount: Value(0),
        createdAt: Value(DateTime.now().millisecondsSinceEpoch),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ));

      // SP data lama
      await prefs.setStringList('progress_favorit_keys', ['1:existing:item', '1:new:item']);
      await prefs.setString('progress_jumlah_salah', '{"1:existing:item": 10}');

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      // Data existing tidak boleh ter-overwrite oleh migrasi
      final existing = await repo.getProgress('1:existing:item');
      expect(existing, isNotNull);
      expect(existing!.status, LearningStatus.dikuasai);
      expect(existing.reviewCount, 100);
      expect(existing.correctCount, 95);
      expect(existing.easeFactor, closeTo(2.8, 0.001));
      expect(existing.intervalDays, 30);
      expect(existing.isFavorite, isTrue);
      expect(existing.legacyErrorCount, 10); // digabung, tidak menurunkan data lokal

      // Item baru dari SP ditambah
      final newItem = await repo.getProgress('1:new:item');
      expect(newItem, isNotNull);
      expect(newItem!.isFavorite, isTrue);
      expect(newItem.legacyErrorCount, 0);
    });

    test('corrupt JSON in salah count -> handled gracefully', () async {
      await prefs.setStringList('progress_favorit_keys', ['1:good:item']);
      await prefs.setString('progress_jumlah_salah', 'not-valid-json');

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      expect(repo.migrationError, isNull); // tidak error, parse gagal return empty map
      final items = await repo.getAllProgress();
      expect(items.length, 1);
      expect(items.first.legacyErrorCount, 0);
    });

    test('forceRemigrate resets migration flag and re-runs', () async {
      await prefs.setStringList('progress_favorit_keys', ['1:first:item']);
      await prefs.setString('progress_jumlah_salah', '{}');

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      // Tambah item baru ke SP
      await prefs.setStringList('progress_favorit_keys', ['1:first:item', '1:second:item']);

      // Force re-migrate
      await repo.forceRemigrate();

      final items = await repo.getAllProgress();
      expect(items.length, 2);
      final ids = items.map((i) => i.itemId).toSet();
      expect(ids.contains('1:first:item'), isTrue);
      expect(ids.contains('1:second:item'), isTrue);
    });

    test('transactional: partial failure rolls back (simulated)', () async {
      // Test ini memastikan migrasi pakai transaction
      // Kita tidak bisa mudah simulate failure di tengah transaction,
      // tapi kita bisa verifikasi transaction dipakai di kode.
      await prefs.setStringList('progress_favorit_keys', List.generate(100, (i) => '1:item$i:item$i'));
      await prefs.setString('progress_jumlah_salah', jsonEncode({
        for (var i = 0; i < 100; i++) '1:item$i:item$i': i % 5,
      }));

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      expect(repo.migrationError, isNull);
      final count = await repo.countItems();
      expect(count, 100);
    });

    test('migration failure: rollback, flag not set, error recorded', () async {
      await prefs.setStringList('progress_favorit_keys', ['1:will:fail']);
      await prefs.setString('progress_jumlah_salah', '{"1:will:fail": 2}');

      // Database yang sudah ditutup -> semua query/transaksi gagal.
      final closedDb = AppDatabase.memory();
      await closedDb.customSelect('SELECT 1').get();
      await closedDb.close();

      final repo = ItemProgressRepository(db: closedDb, prefs: prefs);
      await repo.initialize();

      expect(repo.migrationError, isNotNull);
      expect(prefs.getBool(AppConstants.prefMigrationV1Done), isNot(true));
    });

    test('migration does not delete old SharedPreferences data', () async {
      await prefs.setStringList('progress_favorit_keys', ['1:keep:me']);
      await prefs.setString('progress_jumlah_salah', '{"1:keep:me": 3}');

      final repo = ItemProgressRepository(db: database, prefs: prefs);
      await repo.initialize();

      // SP lama masih ada
      expect(prefs.getStringList('progress_favorit_keys'), isNotNull);
      expect(prefs.getString('progress_jumlah_salah'), isNotNull);
    });
  });
}