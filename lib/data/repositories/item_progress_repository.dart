import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';
import '../models/item_progress.dart';

/// Repository untuk mengelola progres item kosakata (ItemProgress).
/// Menggunakan Drift (SQLite) sebagai backend utama.
/// Mendukung migrasi sekali jalan dari SharedPreferences lama.
class ItemProgressRepository extends ChangeNotifier {
  final AppDatabase _db;
  SharedPreferences? _prefs;

  bool _isInitialized = false;
  bool _isMigrating = false;
  bool _disposed = false;
  String? _migrationError;
  String? _lastError;

  ItemProgressRepository({required AppDatabase db, SharedPreferences? prefs})
      : this._(db, prefs);

  ItemProgressRepository._(this._db, this._prefs);

  Future<SharedPreferences> _getPrefs() async =>
      _prefs ??= await SharedPreferences.getInstance();

  bool get isInitialized => _isInitialized;
  bool get isMigrating => _isMigrating;
  String? get migrationError => _migrationError;
  String? get lastError => _lastError;

  /// Inisialisasi repository: buka DB, jalankan migrasi jika perlu.
  Future<void> initialize() async {
    if (_isInitialized) return;

    _migrationError = null;
    _lastError = null;

    try {
      // Cek apakah migrasi sudah pernah dilakukan
      final prefs = await _getPrefs();
      final migrationDone =
          prefs.getBool(AppConstants.prefMigrationV1Done) ?? false;
      if (!migrationDone) {
        await _migrateFromSharedPreferences(prefs);
      }
    } catch (e, stack) {
      _lastError = 'Inisialisasi gagal: $e';
      debugPrint('Init error: $e\n$stack');
    }

    _isInitialized = true;
    _kabari();
  }

  /// Migrasi data dari SharedPreferences lama ke Drift.
  /// Idempotent: aman dijalankan berulang, tidak membuat duplikat.
  /// Transactional: gagal total = rollback, tidak ada data parsial.
  Future<void> _migrateFromSharedPreferences(SharedPreferences prefs) async {
    if (_isMigrating) return;
    _isMigrating = true;
    _migrationError = null;
    _kabari();

    try {
      // 1. Baca data lama
      final favoritKeys =
          prefs.getStringList(AppConstants.prefFavoritKeys) ?? <String>[];
      final rawSalah = prefs.getString(AppConstants.prefJumlahSalah);
      final Map<String, int> jumlahSalah = _parseMapSalah(rawSalah);

      if (favoritKeys.isEmpty && jumlahSalah.isEmpty) {
        // Tidak ada data lama, tandai migrasi selesai
        await prefs.setBool(AppConstants.prefMigrationV1Done, true);
        _isMigrating = false;
        _kabari();
        return;
      }

      // 2. Kumpulkan semua itemId yang perlu dimigrasi
      final allItemIds = <String>{};
      allItemIds.addAll(favoritKeys);
      allItemIds.addAll(jumlahSalah.keys);

      // 3. Validasi itemId format: "nomorBab:kana:romaji"
      final validItems = <String, ({int nomorBab, bool isFav, int legacyErrorCount})>{};
      for (final itemId in allItemIds) {
        final parts = itemId.split(':');
        if (parts.length != 3) {
          debugPrint('Migrasi: itemId format tidak valid, dilewati: $itemId');
          continue;
        }
        final nomorBab = int.tryParse(parts[0]);
        if (nomorBab == null) {
          debugPrint('Migrasi: nomorBab bukan angka, dilewati: $itemId');
          continue;
        }
        validItems[itemId] = (
          nomorBab: nomorBab,
          isFav: favoritKeys.contains(itemId),
          legacyErrorCount: jumlahSalah[itemId] ?? 0,
        );
      }

      if (validItems.isEmpty) {
        await prefs.setBool(AppConstants.prefMigrationV1Done, true);
        _isMigrating = false;
        _kabari();
        return;
      }

      // 4. Transaksi: insert/update per item
      final now = DateTime.now().millisecondsSinceEpoch;
      await _db.transaction(() async {
        for (final entry in validItems.entries) {
          final itemId = entry.key;
          final data = entry.value;

          // Cek apakah sudah ada (idempotent)
          final existing = await _db.getItemProgress(itemId);
          if (existing != null) {
            // Update hanya field yang relevan dari migrasi.
            // Jangan turunkan nilai yang sudah tersimpan (pertahankan data lokal).
            final legacy = existing.legacyErrorCount > data.legacyErrorCount
                ? existing.legacyErrorCount
                : data.legacyErrorCount;
            final fav = (existing.isFavorite == 1 || data.isFav) ? 1 : 0;
            await _db.upsertItemProgress(ItemProgressTableCompanion(
              itemId: Value(itemId),
              isFavorite: Value(fav),
              legacyErrorCount: Value(legacy),
              updatedAt: Value(now),
            ));
          } else {
            // Insert baru dengan default SM-2
            await _db.upsertItemProgress(ItemProgressTableCompanion(
              itemId: Value(itemId),
              nomorBab: Value(data.nomorBab),
              status: const Value(1), // LearningStatus.belajar
              reviewCount: const Value(0),
              correctCount: const Value(0),
              recognitionCorrect: const Value(0),
              recognitionTotal: const Value(0),
              recallCorrect: const Value(0),
              recallTotal: const Value(0),
              listeningCorrect: const Value(0),
              listeningTotal: const Value(0),
              contextualCorrect: const Value(0),
              contextualTotal: const Value(0),
              easeFactor: const Value(2.5),
              intervalDays: const Value(0),
              lastReviewed: const Value.absent(),
              nextReviewDue: const Value(0), // due sekarang
              isFavorite: Value(data.isFav ? 1 : 0),
              legacyErrorCount: Value(data.legacyErrorCount),
              createdAt: Value(now),
              updatedAt: Value(now),
            ));
          }
        }
      });

      // 5. Tandai migrasi selesai
      await prefs.setBool(AppConstants.prefMigrationV1Done, true);
      _migrationError = null;
    } catch (e, stack) {
      _migrationError = 'Migrasi gagal: $e';
      debugPrint('Migration error: $e\n$stack');
    } finally {
      _isMigrating = false;
      _kabari();
    }
  }

  /// Parse map salah dari JSON string (sama seperti ProgressRepository lama)
  Map<String, int> _parseMapSalah(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return <String, int>{};
    }
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return <String, int>{};
      final hasil = <String, int>{};
      decoded.forEach((key, value) {
        if (value is int && value > 0) {
          hasil[key] = value;
        }
      });
      return hasil;
    } on FormatException {
      return <String, int>{};
    }
  }

  /// Force re-migrasi (untuk testing/debug)
  Future<void> forceRemigrate() async {
    final prefs = await _getPrefs();
    await prefs.setBool(AppConstants.prefMigrationV1Done, false);
    _isInitialized = false;
    await initialize();
  }

  // ========== QUERY METHODS ==========

  /// Get progress untuk satu item
  Future<ItemProgress?> getProgress(String itemId) async {
    _checkInitialized();
    final data = await _db.getItemProgress(itemId);
    return data != null ? ItemProgress.fromTable(data) : null;
  }

  /// Get progress untuk banyak item (batch)
  Future<Map<String, ItemProgress>> getProgressBatch(Iterable<String> itemIds) async {
    _checkInitialized();
    final result = <String, ItemProgress>{};
    for (final id in itemIds) {
      final data = await _db.getItemProgress(id);
      if (data != null) result[id] = ItemProgress.fromTable(data);
    }
    return result;
  }

  /// Get all progress
  Future<List<ItemProgress>> getAllProgress() async {
    _checkInitialized();
    final rows = await _db.getAllItemProgress();
    return rows.map(ItemProgress.fromTable).toList();
  }

  /// Get due items (nextReviewDue <= now)
  Future<List<ItemProgress>> getDueItems() async {
    _checkInitialized();
    final rows = await _db.getDueItems();
    return rows.map(ItemProgress.fromTable).toList();
  }

  /// Get weak items (status == lemah)
  Future<List<ItemProgress>> getWeakItems() async {
    _checkInitialized();
    final rows = await _db.getWeakItems();
    return rows.map(ItemProgress.fromTable).toList();
  }

  /// Get favorite items
  Future<List<ItemProgress>> getFavoriteItems() async {
    _checkInitialized();
    final rows = await _db.getFavoriteItems();
    return rows.map(ItemProgress.fromTable).toList();
  }

  /// Get items with legacy errors
  Future<List<ItemProgress>> getLegacyErrorItems() async {
    _checkInitialized();
    final rows = await _db.getLegacyErrorItems();
    return rows.map(ItemProgress.fromTable).toList();
  }

  /// Get items by chapter
  Future<List<ItemProgress>> getItemsByChapter(int nomorBab) async {
    _checkInitialized();
    final rows = await _db.getItemsByChapter(nomorBab);
    return rows.map(ItemProgress.fromTable).toList();
  }

  /// Upsert (insert or update) progress
  Future<void> upsertProgress(ItemProgress progress) async {
    _checkInitialized();
    await _db.upsertItemProgress(progress.toCompanion());
    _kabari();
  }

  /// Update progress dari sesi latihan
  Future<void> updateFromSession({
    required String itemId,
    required bool isCorrect,
    required bool isRecognition, // true = JP→ID, false = ID→JP
    bool isListening = false,
    bool isContextual = false,
    ErrorRecord? errorRecord,
  }) async {
    _checkInitialized();
    final existing = await _db.getItemProgress(itemId);
    ItemProgress progress;
    if (existing != null) {
      progress = ItemProgress.fromTable(existing);
    } else {
      // Buat baru dengan default
      final parts = itemId.split(':');
      final nomorBab = parts.length == 3 ? int.tryParse(parts[0]) ?? 1 : 1;
      progress = ItemProgress(itemId: itemId, nomorBab: nomorBab);
    }

    // Update counters
    progress = progress.copyWith(
      reviewCount: progress.reviewCount + 1,
      correctCount: progress.correctCount + (isCorrect ? 1 : 0),
      updatedAt: DateTime.now(),
    );

    if (isListening) {
      progress = progress.copyWith(
        listeningTotal: progress.listeningTotal + 1,
        listeningCorrect: progress.listeningCorrect + (isCorrect ? 1 : 0),
      );
    } else if (isContextual) {
      progress = progress.copyWith(
        contextualTotal: progress.contextualTotal + 1,
        contextualCorrect: progress.contextualCorrect + (isCorrect ? 1 : 0),
      );
    } else if (isRecognition) {
      progress = progress.copyWith(
        recognitionTotal: progress.recognitionTotal + 1,
        recognitionCorrect: progress.recognitionCorrect + (isCorrect ? 1 : 0),
      );
    } else {
      progress = progress.copyWith(
        recallTotal: progress.recallTotal + 1,
        recallCorrect: progress.recallCorrect + (isCorrect ? 1 : 0),
      );
    }

    // Record error jika salah
    if (!isCorrect && errorRecord != null) {
      progress = progress.copyWith(
        errorHistory: [...progress.errorHistory, errorRecord],
      );
    }

    await _db.upsertItemProgress(progress.toCompanion());
    _kabari();
  }

  /// Update SRS fields (dipakai Phase 1)
  Future<void> updateSrsFields({
    required String itemId,
    required double easeFactor,
    required int intervalDays,
    required DateTime lastReviewed,
    required DateTime nextReviewDue,
    required LearningStatus status,
  }) async {
    _checkInitialized();
    final existing = await _db.getItemProgress(itemId);
    if (existing == null) return;

    final progress = ItemProgress.fromTable(existing).copyWith(
      easeFactor: easeFactor,
      intervalDays: intervalDays,
      lastReviewed: lastReviewed,
      nextReviewDue: nextReviewDue,
      status: status,
      updatedAt: DateTime.now(),
    );

    await _db.upsertItemProgress(progress.toCompanion());
    _kabari();
  }

  /// Toggle favorite
  Future<void> toggleFavorite(String itemId) async {
    _checkInitialized();
    final existing = await _db.getItemProgress(itemId);
    if (existing == null) return;

    final progress = ItemProgress.fromTable(existing).copyWith(
      isFavorite: existing.isFavorite != 1,
      updatedAt: DateTime.now(),
    );
    await _db.upsertItemProgress(progress.toCompanion());
    _kabari();
  }

  /// Delete progress for item
  Future<void> deleteProgress(String itemId) async {
    _checkInitialized();
    await _db.deleteItemProgress(itemId);
    _kabari();
  }

  /// Delete all progress for chapter
  Future<void> deleteChapterProgress(int nomorBab) async {
    _checkInitialized();
    await _db.deleteChapterProgress(nomorBab);
    _kabari();
  }

  /// Count total items
  Future<int> countItems() async {
    _checkInitialized();
    return _db.countItems();
  }

  /// Count by status
  Future<Map<LearningStatus, int>> countByStatus() async {
    _checkInitialized();
    final raw = await _db.countByStatus();
    return {
      for (final e in raw.entries)
        LearningStatus.fromValue(e.key): e.value
    };
  }

  void _checkInitialized() {
    if (!_isInitialized) {
      throw StateError('ItemProgressRepository belum diinisialisasi. Panggil initialize() dulu.');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _kabari() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}