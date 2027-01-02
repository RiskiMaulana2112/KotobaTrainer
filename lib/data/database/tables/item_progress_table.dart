import 'package:drift/drift.dart';

/// Tabel progres per item kosakata (kotoba).
/// Kunci stabil: progressKey = "nomorBab:kana:romaji"
class ItemProgressTable extends Table {
  /// Kunci unik stabil: "nomorBab:kana:romaji"
  /// Tetap valid meski urutan item di JSON berubah.
  TextColumn get itemId => text()();

  /// Nomor bab asal (denormalisasi untuk query cepat per bab)
  IntColumn get nomorBab => integer()();

  /// Status pembelajaran: 0=baru, 1=belajar, 2=lemah, 3=review, 4=dikuasai
  IntColumn get status => integer().withDefault(const Constant(0))();

  /// Total review (benar + salah)
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();

  /// Jumlah jawaban benar total
  IntColumn get correctCount => integer().withDefault(const Constant(0))();

  /// Recognition: JP → ID
  IntColumn get recognitionCorrect => integer().withDefault(const Constant(0))();
  IntColumn get recognitionTotal => integer().withDefault(const Constant(0))();

  /// Recall: ID → JP
  IntColumn get recallCorrect => integer().withDefault(const Constant(0))();
  IntColumn get recallTotal => integer().withDefault(const Constant(0))();

  /// Listening: audio → arti/ketik
  IntColumn get listeningCorrect => integer().withDefault(const Constant(0))();
  IntColumn get listeningTotal => integer().withDefault(const Constant(0))();

  /// Contextual: kalimat → arti target
  IntColumn get contextualCorrect => integer().withDefault(const Constant(0))();
  IntColumn get contextualTotal => integer().withDefault(const Constant(0))();

  /// Faktor kemudahan SM-2 (default 2.5)
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();

  /// Interval hari ke depan (0 = due sekarang)
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();

  /// Timestamp review terakhir (milliseconds since epoch, nullable)
  IntColumn get lastReviewed => integer().nullable()();

  /// Timestamp jadwal review berikutnya (milliseconds since epoch, nullable)
  IntColumn get nextReviewDue => integer().nullable()();

  /// Favorit (boolean sebagai integer 0/1)
  IntColumn get isFavorite => integer().withDefault(const Constant(0))();

  /// Jumlah kesalahan lama (dari SharedPreferences migrasi)
  /// Disimpan terpisah agar tidak tercampur dengan reviewCount yang baru.
  IntColumn get legacyErrorCount => integer().withDefault(const Constant(0))();

  /// Timestamp dibuat (milliseconds since epoch)
  IntColumn get createdAt =>
      integer().clientDefault(() => DateTime.now().millisecondsSinceEpoch)();

  /// Timestamp diperbarui (milliseconds since epoch)
  IntColumn get updatedAt =>
      integer().clientDefault(() => DateTime.now().millisecondsSinceEpoch)();

  @override
  Set<Column> get primaryKey => {itemId};
}