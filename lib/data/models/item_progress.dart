import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// Status pembelajaran item
enum LearningStatus {
  baru(0),
  belajar(1),
  lemah(2),
  review(3),
  dikuasai(4);

  final int value;
  const LearningStatus(this.value);

  static LearningStatus fromValue(int v) => LearningStatus.values.firstWhere(
    (e) => e.value == v,
    orElse: () => LearningStatus.baru,
  );
}

/// Tipe error untuk analisis kesalahan
enum ErrorType {
  arti,
  recognition,
  recall,
  reading,
  listening,
  typing,
  konteks,
}

/// Record error history (belum dipersist di schema v1; disiapkan Phase 2).
class ErrorRecord {
  final ErrorType type;
  final DateTime timestamp;
  final String? userAnswer;
  final String? correctAnswer;
  final String mode; // flashcard, typing, multiple_choice, listening, contextual

  const ErrorRecord({
    required this.type,
    required this.timestamp,
    this.userAnswer,
    this.correctAnswer,
    required this.mode,
  });
}

/// Model progres item kosakata (domain model)
/// Dipakai di UI dan business logic, terpisah dari Drift table class.
class ItemProgress {
  final String itemId; // "nomorBab:kana:romaji"
  final int nomorBab;
  LearningStatus status;
  int reviewCount;
  int correctCount;
  int recognitionCorrect;
  int recognitionTotal;
  int recallCorrect;
  int recallTotal;
  int listeningCorrect;
  int listeningTotal;
  int contextualCorrect;
  int contextualTotal;
  double easeFactor;
  int intervalDays;
  DateTime? lastReviewed;
  DateTime? nextReviewDue;
  final List<ErrorRecord> errorHistory;
  bool isFavorite;
  int legacyErrorCount; // dari migrasi SharedPreferences lama
  final DateTime createdAt;
  DateTime updatedAt;

  ItemProgress({
    required this.itemId,
    required this.nomorBab,
    this.status = LearningStatus.baru,
    this.reviewCount = 0,
    this.correctCount = 0,
    this.recognitionCorrect = 0,
    this.recognitionTotal = 0,
    this.recallCorrect = 0,
    this.recallTotal = 0,
    this.listeningCorrect = 0,
    this.listeningTotal = 0,
    this.contextualCorrect = 0,
    this.contextualTotal = 0,
    this.easeFactor = 2.5,
    this.intervalDays = 0,
    this.lastReviewed,
    this.nextReviewDue,
    List<ErrorRecord>? errorHistory,
    this.isFavorite = false,
    this.legacyErrorCount = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : errorHistory = errorHistory ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Buat dari Drift table data
  factory ItemProgress.fromTable(ItemProgressTableData t) {
    return ItemProgress(
      itemId: t.itemId,
      nomorBab: t.nomorBab,
      status: LearningStatus.fromValue(t.status),
      reviewCount: t.reviewCount,
      correctCount: t.correctCount,
      recognitionCorrect: t.recognitionCorrect,
      recognitionTotal: t.recognitionTotal,
      recallCorrect: t.recallCorrect,
      recallTotal: t.recallTotal,
      listeningCorrect: t.listeningCorrect,
      listeningTotal: t.listeningTotal,
      contextualCorrect: t.contextualCorrect,
      contextualTotal: t.contextualTotal,
      easeFactor: t.easeFactor,
      intervalDays: t.intervalDays,
      lastReviewed: t.lastReviewed != null
          ? DateTime.fromMillisecondsSinceEpoch(t.lastReviewed!)
          : null,
      nextReviewDue: t.nextReviewDue != null
          ? DateTime.fromMillisecondsSinceEpoch(t.nextReviewDue!)
          : null,
      errorHistory: [], // errorHistory tidak disimpan di DB v1, bisa di-extend nanti
      isFavorite: t.isFavorite == 1,
      legacyErrorCount: t.legacyErrorCount,
      createdAt: DateTime.fromMillisecondsSinceEpoch(t.createdAt),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(t.updatedAt),
    );
  }

  /// Konversi ke Drift companion untuk insert/update
  ItemProgressTableCompanion toCompanion() {
    final now = DateTime.now().millisecondsSinceEpoch;
    return ItemProgressTableCompanion(
      itemId: Value(itemId),
      nomorBab: Value(nomorBab),
      status: Value(status.value),
      reviewCount: Value(reviewCount),
      correctCount: Value(correctCount),
      recognitionCorrect: Value(recognitionCorrect),
      recognitionTotal: Value(recognitionTotal),
      recallCorrect: Value(recallCorrect),
      recallTotal: Value(recallTotal),
      listeningCorrect: Value(listeningCorrect),
      listeningTotal: Value(listeningTotal),
      contextualCorrect: Value(contextualCorrect),
      contextualTotal: Value(contextualTotal),
      easeFactor: Value(easeFactor),
      intervalDays: Value(intervalDays),
      lastReviewed: lastReviewed != null
          ? Value(lastReviewed!.millisecondsSinceEpoch)
          : const Value.absent(),
      nextReviewDue: nextReviewDue != null
          ? Value(nextReviewDue!.millisecondsSinceEpoch)
          : const Value.absent(),
      isFavorite: Value(isFavorite ? 1 : 0),
      legacyErrorCount: Value(legacyErrorCount),
      createdAt: Value(createdAt.millisecondsSinceEpoch),
      updatedAt: Value(now),
    );
  }

  /// Copy with untuk immutability pattern
  ItemProgress copyWith({
    String? itemId,
    int? nomorBab,
    LearningStatus? status,
    int? reviewCount,
    int? correctCount,
    int? recognitionCorrect,
    int? recognitionTotal,
    int? recallCorrect,
    int? recallTotal,
    int? listeningCorrect,
    int? listeningTotal,
    int? contextualCorrect,
    int? contextualTotal,
    double? easeFactor,
    int? intervalDays,
    DateTime? lastReviewed,
    DateTime? nextReviewDue,
    List<ErrorRecord>? errorHistory,
    bool? isFavorite,
    int? legacyErrorCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ItemProgress(
      itemId: itemId ?? this.itemId,
      nomorBab: nomorBab ?? this.nomorBab,
      status: status ?? this.status,
      reviewCount: reviewCount ?? this.reviewCount,
      correctCount: correctCount ?? this.correctCount,
      recognitionCorrect: recognitionCorrect ?? this.recognitionCorrect,
      recognitionTotal: recognitionTotal ?? this.recognitionTotal,
      recallCorrect: recallCorrect ?? this.recallCorrect,
      recallTotal: recallTotal ?? this.recallTotal,
      listeningCorrect: listeningCorrect ?? this.listeningCorrect,
      listeningTotal: listeningTotal ?? this.listeningTotal,
      contextualCorrect: contextualCorrect ?? this.contextualCorrect,
      contextualTotal: contextualTotal ?? this.contextualTotal,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      nextReviewDue: nextReviewDue ?? this.nextReviewDue,
      errorHistory: errorHistory ?? this.errorHistory,
      isFavorite: isFavorite ?? this.isFavorite,
      legacyErrorCount: legacyErrorCount ?? this.legacyErrorCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Apakah item jatuh tempo untuk direview
  bool get isDue {
    if (nextReviewDue == null) return true;
    return DateTime.now().isAfter(nextReviewDue!) || DateTime.now().isAtSameMomentAs(nextReviewDue!);
  }

  /// Akurasi overall (0.0 - 1.0)
  double get accuracy => reviewCount == 0 ? 0.0 : correctCount / reviewCount;

  /// Akurasi recognition
  double get recognitionAccuracy => recognitionTotal == 0 ? 0.0 : recognitionCorrect / recognitionTotal;

  /// Akurasi recall
  double get recallAccuracy => recallTotal == 0 ? 0.0 : recallCorrect / recallTotal;

  /// Akurasi listening
  double get listeningAccuracy => listeningTotal == 0 ? 0.0 : listeningCorrect / listeningTotal;

  /// Akurasi contextual
  double get contextualAccuracy => contextualTotal == 0 ? 0.0 : contextualCorrect / contextualTotal;

  @override
  String toString() {
    return 'ItemProgress(itemId: $itemId, status: $status, reviewCount: $reviewCount, accuracy: ${(accuracy * 100).toStringAsFixed(1)}%, due: $nextReviewDue)';
  }
}