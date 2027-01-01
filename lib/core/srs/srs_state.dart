/// State SRS yang tidak bergantung pada UI maupun database.
///
/// `repetitions` adalah jumlah review berhasil berturut-turut (SM-2 `n`).
/// Catatan: kolom `repetitions` belum ada di schema Drift v1, jadi nilai ini
/// hanya hidup di memori sampai Phase 1B menambah kolomnya. Selama itu,
/// integrator boleh menurunkannya dari state sebelumnya atau mulai dari 0.
class SrsState {
  /// Ease factor saat ini (SM-2 EF). Default 2.5, minimum 1.3.
  final double easeFactor;

  /// Interval terakhir dalam hari (SM-2 `I(n)`).
  final int intervalDays;

  /// Jumlah review berhasil berturut-turut (SM-2 `n`).
  final int repetitions;

  /// Waktu review terakhir.
  final DateTime? lastReviewed;

  /// Waktu berikutnya item jatuh tempo.
  final DateTime? nextReviewDue;

  const SrsState({
    this.easeFactor = 2.5,
    this.intervalDays = 0,
    this.repetitions = 0,
    this.lastReviewed,
    this.nextReviewDue,
  });

  SrsState copyWith({
    double? easeFactor,
    int? intervalDays,
    int? repetitions,
    DateTime? lastReviewed,
    DateTime? nextReviewDue,
  }) {
    return SrsState(
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      repetitions: repetitions ?? this.repetitions,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      nextReviewDue: nextReviewDue ?? this.nextReviewDue,
    );
  }

  @override
  String toString() {
    return 'SrsState(easeFactor: $easeFactor, intervalDays: $intervalDays, '
        'repetitions: $repetitions, lastReviewed: $lastReviewed, '
        'nextReviewDue: $nextReviewDue)';
  }
}
