import 'srs_rating.dart';
import 'srs_state.dart';

/// Kontrak scheduler SRS.
///
/// Dibuat sebagai antarmuka agar algoritma lain (mis. FSRS di masa depan) bisa
/// ditambahkan tanpa mengubah pemanggil maupun UI. Implementasi tidak boleh
/// bergantung pada Flutter, Drift, atau SharedPreferences.
abstract class SrsScheduler {
  /// State awal untuk item yang belum pernah direview.
  SrsState initial();

  /// Hitung state berikutnya setelah satu review dengan [rating].
  ///
  /// [now] dapat diinjeksi agar hasil deterministik pada test; bila null,
  /// memakai waktu saat ini.
  SrsState review({
    required SrsState state,
    required SrsRating rating,
    DateTime? now,
  });
}
