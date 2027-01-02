import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/item_progress_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [ItemProgressTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Database in-memory untuk pengujian (tidak menyentuh disk).
  AppDatabase.memory() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Future schema migrations go here
      },
      beforeOpen: (details) async {
        // Enable foreign keys
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// Insert atau update item progress (upsert).
  ///
  /// Catatan: `insertOnConflictUpdate` tetap memvalidasi field wajib
  /// (`nomorBab`) pada jalur konflik, sehingga companion yang hanya berisi
  /// sebagian field (mis. update parsial saat migrasi) akan gagal. Karena itu
  /// kita pilih eksplisit antara insert dan update.
  Future<void> upsertItemProgress(ItemProgressTableCompanion entry) async {
    final id = entry.itemId.present ? entry.itemId.value : null;
    if (id == null) {
      await into(itemProgressTable).insert(entry);
      return;
    }
    final exists = await getItemProgress(id);
    if (exists == null) {
      await into(itemProgressTable).insert(entry);
    } else {
      await (update(itemProgressTable)..where((t) => t.itemId.equals(id)))
          .write(entry);
    }
  }

  /// Get item progress by itemId
  Future<ItemProgressTableData?> getItemProgress(String itemId) async {
    return (select(itemProgressTable)..where((t) => t.itemId.equals(itemId)))
        .getSingleOrNull();
  }

  /// Get all item progress
  Future<List<ItemProgressTableData>> getAllItemProgress() async {
    return select(itemProgressTable).get();
  }

  /// Get items due for review (nextReviewDue <= now)
  Future<List<ItemProgressTableData>> getDueItems() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return (select(itemProgressTable)
          ..where((t) => t.nextReviewDue.isNotNull() & t.nextReviewDue.isSmallerOrEqualValue(now))
          ..orderBy([(t) => OrderingTerm.asc(t.nextReviewDue)]))
        .get();
  }

  /// Get weak items (status == lemah = 2)
  Future<List<ItemProgressTableData>> getWeakItems() async {
    return (select(itemProgressTable)
          ..where((t) => t.status.equals(2))
          ..orderBy([(t) => OrderingTerm.desc(t.reviewCount)]))
        .get();
  }

  /// Get favorite items
  Future<List<ItemProgressTableData>> getFavoriteItems() async {
    return (select(itemProgressTable)
          ..where((t) => t.isFavorite.equals(1)))
        .get();
  }

  /// Get items with legacy errors (legacyErrorCount > 0)
  Future<List<ItemProgressTableData>> getLegacyErrorItems() async {
    return (select(itemProgressTable)
          ..where((t) => t.legacyErrorCount.isBiggerThanValue(0))
          ..orderBy([(t) => OrderingTerm.desc(t.legacyErrorCount)]))
        .get();
  }

  /// Get items by chapter
  Future<List<ItemProgressTableData>> getItemsByChapter(int nomorBab) async {
    return (select(itemProgressTable)
          ..where((t) => t.nomorBab.equals(nomorBab)))
        .get();
  }

  /// Delete item progress
  Future<int> deleteItemProgress(String itemId) async {
    return (delete(itemProgressTable)..where((t) => t.itemId.equals(itemId))).go();
  }

  /// Delete all progress for a chapter
  Future<int> deleteChapterProgress(int nomorBab) async {
    return (delete(itemProgressTable)..where((t) => t.nomorBab.equals(nomorBab))).go();
  }

  /// Count total items
  Future<int> countItems() async {
    final countExpr = itemProgressTable.itemId.count();
    final query = selectOnly(itemProgressTable)..addColumns([countExpr]);
    final row = await query.getSingleOrNull();
    return row?.read(countExpr) ?? 0;
  }

  /// Count items by status
  Future<Map<int, int>> countByStatus() async {
    final countExpr = itemProgressTable.itemId.count();
    final query = selectOnly(itemProgressTable)
      ..addColumns([itemProgressTable.status, countExpr])
      ..groupBy([itemProgressTable.status]);
    final rows = await query.get();
    return {
      for (final r in rows)
        r.read(itemProgressTable.status)!: r.read(countExpr)!,
    };
  }
}

/// Buka koneksi database SQLite native
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'kotoba_trainer.db'));
    return NativeDatabase.createInBackground(file);
  });
}