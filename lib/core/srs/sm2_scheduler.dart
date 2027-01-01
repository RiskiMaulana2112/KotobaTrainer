import 'srs_rating.dart';
import 'srs_scheduler.dart';
import 'srs_state.dart';

/// Implementasi algoritma SM-2 (SuperMemo 2) sesuai spesifikasi asli
/// (P. A. Wozniak, 1990 — https://super-memory.org/english/ol/sm2.htm).
///
/// Urutan pemrosesan satu review mengikuti spesifikasi:
/// 1. Hitung interval dengan **ease factor lama** (sebelum review ini).
/// 2. Hitung ease factor baru.
/// 3. Reset repetisi bila review gagal.
///
/// Aturan:
/// - Ease factor awal 2.5, minimum 1.3.
/// - Interval: `I(1) = 1`, `I(2) = 6`, `I(n) = ceil(I(n-1) * EF)` untuk n>2.
///   Spesifikasi: "If interval is a fraction, round it up to the nearest
///   integer" → memakai `ceil`, bukan `round`.
/// - Ease factor baru:
///   `EF' = EF + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02))`, di-clamp ke 1.3.
///   `EF'` dipakai untuk interval **berikutnya**; interval review ini memakai
///   `EF` lama karena langkah interval mendahului langkah update EF.
/// - `quality < 3` (rating [SrsRating.again]): repetisi di-reset ke 0 dan
///   interval kembali ke `I(1) = 1`. Ease factor **tetap** diperbarui lewat
///   rumus di atas; frasa "without changing the E-Factor" pada langkah 6
///   berarti EF tidak di-reset ke 2.5 saat memulai ulang, bukan berarti
///   langkah 5 dilewati.
/// - `nextReviewDue = now + interval` hari.
///
/// Catatan sesi (langkah 7 spesifikasi) — **belum diimplementasikan di sini**:
/// item dengan kualitas < 4 (`again` dan `hard`) harus diulang pada sesi hari
/// yang sama sampai memperoleh kualitas >= 4 (`good`/`easy`). Itu urusan
/// lapisan sesi/UI dan akan diimplementasikan di Phase 1B.
///
/// Implementasi ini murni perhitungan: tidak menyentuh UI maupun database.
class Sm2Scheduler implements SrsScheduler {
  /// Ease factor awal SM-2.
  static const double initialEaseFactor = 2.5;

  /// Batas bawah ease factor SM-2.
  static const double minEaseFactor = 1.3;

  const Sm2Scheduler();

  @override
  SrsState initial() => const SrsState(easeFactor: initialEaseFactor);

  @override
  SrsState review({
    required SrsState state,
    required SrsRating rating,
    DateTime? now,
  }) {
    final at = now ?? DateTime.now();
    final quality = rating.quality;
    // Interval memakai EF lama; EF baru dihitung setelah interval.
    final oldEaseFactor = state.easeFactor;

    final int repetitions;
    final int intervalDays;
    if (!rating.isSuccessful) {
      // Gagal: mulai ulang repetisi dari awal, interval I(1) = 1 hari.
      repetitions = 0;
      intervalDays = 1;
    } else {
      repetitions = state.repetitions + 1;
      if (repetitions == 1) {
        intervalDays = 1;
      } else if (repetitions == 2) {
        intervalDays = 6;
      } else {
        // SM-2: I(n) = ceil(I(n-1) * EF) dengan EF lama.
        final grown = (state.intervalDays * oldEaseFactor).ceil();
        intervalDays = grown < 1 ? 1 : grown;
      }
    }

    return SrsState(
      easeFactor: _nextEaseFactor(oldEaseFactor, quality),
      intervalDays: intervalDays,
      repetitions: repetitions,
      lastReviewed: at,
      nextReviewDue: at.add(Duration(days: intervalDays)),
    );
  }

  /// Hitung ease factor berikutnya, di-clamp ke [minEaseFactor].
  double _nextEaseFactor(double current, int quality) {
    final delta = 0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02);
    final next = current + delta;
    return next < minEaseFactor ? minEaseFactor : next;
  }
}
