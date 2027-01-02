class AppConstants {
  const AppConstants._();

  static const String appName = 'Kotoba Trainer';

  /// Folder asset bawaan (wajib diakhiri tanda "/").
  static const String builtInDataDir = 'assets/data/';

  /// Nama subfolder di folder dokumen aplikasi untuk bab hasil import.
  static const String importedDataDirName = 'imported_bab';

  /// Batas ukuran file JSON import (5 MB) untuk mencegah crash memori.
  static const int maxImportFileBytes = 5 * 1024 * 1024;

  /// Pola penamaan file bab bawaan di dalam [builtInDataDir].
  static const String builtInBabPrefix = 'bab_';
  static const String jsonExtension = '.json';

  /// Path relatif untuk audioplayers (tanpa awalan "assets/" karena
  /// AssetSource menambahkannya secara otomatis).
  static const String correctSoundAsset = 'sounds/correct.mp3';

  /// Pengaturan default TTS bahasa Jepang.
  static const String ttsLanguageCode = 'ja-JP';
  static const double defaultSpeechRate = 0.5;
  static const double minSpeechRate = 0.2;
  static const double maxSpeechRate = 1.0;

  /// Kunci penyimpanan SharedPreferences untuk pengaturan.
  static const String prefAutoPlayOnQuestion = 'settings_auto_play_on_question';
  static const String prefCorrectSoundEnabled =
      'settings_correct_sound_enabled';
  static const String prefSpeakOnCorrect = 'settings_speak_on_correct';
  static const String prefSpeechRate = 'settings_speech_rate';

  /// Kunci penyimpanan SharedPreferences untuk progres belajar.
  static const String prefFavoritKeys = 'progress_favorit_keys';
  static const String prefJumlahSalah = 'progress_jumlah_salah';

  /// Penanda migrasi progres lama ke database Drift (idempotensi).
  static const String prefMigrationV1Done = 'migration_v1_done';
}
