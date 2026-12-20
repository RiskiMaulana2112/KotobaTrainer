import '../tts/tts_service.dart';
import 'sound_service.dart';

class FeedbackAudioHelper {
  const FeedbackAudioHelper._();

  /// Menjalankan urutan audio saat jawaban benar:
  /// 1. Hentikan TTS yang mungkin masih berjalan dari soal sebelumnya.
  /// 2. Putar efek "ting" sampai selesai (jika aktif).
  /// 3. Bacakan kana Jepang (jika aktif).
  ///
  /// Mengembalikan:
  /// - `true` jika TTS benar-benar berhasil membacakan kana,
  /// - `false` jika TTS diminta tapi gagal (mis. voice ja-JP belum tersedia),
  /// - `null` jika pembacaan saat benar dimatikan atau dibatalkan di tengah jalan.
  static Future<bool?> putarFeedbackBenar({
    required SoundService soundService,
    required TtsService ttsService,
    required String kana,
    required bool playCorrectSound,
    required bool speakOnCorrect,
    required double speechRate,
    bool Function()? isCancelled,
  }) async {
    await ttsService.berhenti();
    if (isCancelled?.call() == true) {
      return null;
    }

    if (playCorrectSound) {
      await soundService.putarEfekBenarDanTunggu();
      if (isCancelled?.call() == true) {
        return null;
      }
    }

    if (!speakOnCorrect) {
      return null;
    }

    return ttsService.bicaraJepang(kana, speechRate: speechRate);
  }
}
