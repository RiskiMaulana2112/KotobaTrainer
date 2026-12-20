import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../constants/app_constants.dart';

enum StatusVoiceJepang {
  belumDicek,
  sedangMengecek,
  tersedia,
  tidakTersedia,
  gagalCek,
}

class TtsService extends ChangeNotifier {
  FlutterTts? _tts;
  Future<void>? _prosesInisialisasi;
  Future<void>? _prosesCekVoice;
  double? _kecepatanTerakhir;
  bool _sudahDispose = false;

  StatusVoiceJepang _statusVoice = StatusVoiceJepang.belumDicek;
  String? _pesanErrorTerakhir;

  StatusVoiceJepang get statusVoice => _statusVoice;

  String? get pesanErrorTerakhir => _pesanErrorTerakhir;

  bool get voicePerluPerhatian =>
      _statusVoice == StatusVoiceJepang.tidakTersedia ||
      _statusVoice == StatusVoiceJepang.gagalCek;

  Future<void> inisialisasi() {
    if (_sudahDispose) {
      return Future.value();
    }
    _prosesInisialisasi ??= _inisialisasiInternal().catchError((Object e) {
      _prosesInisialisasi = null;
      _pesanErrorTerakhir = 'Gagal menyiapkan mesin TTS: $e';
      _statusVoice = StatusVoiceJepang.gagalCek;
      _kabariPendengar();
    });
    return _prosesInisialisasi!;
  }

  Future<void> _inisialisasiInternal() async {
    _statusVoice = StatusVoiceJepang.sedangMengecek;
    _pesanErrorTerakhir = null;
    _kabariPendengar();

    final instance = _tts ??= FlutterTts();
    await instance.awaitSpeakCompletion(true);
    await instance.setLanguage(AppConstants.ttsLanguageCode);

    final dynamic tersedia = await instance.isLanguageAvailable(
      AppConstants.ttsLanguageCode,
    );
    final bool adaVoice = tersedia == true || tersedia == 1;

    if (adaVoice) {
      _statusVoice = StatusVoiceJepang.tersedia;
    } else {
      _statusVoice = StatusVoiceJepang.tidakTersedia;
      _pesanErrorTerakhir =
          'Voice bahasa Jepang (ja-JP) belum terdeteksi di perangkat ini.';
    }
    _kabariPendengar();
  }

  Future<void> cekVoiceJepang() {
    if (_sudahDispose) {
      return Future.value();
    }
    final prosesBerjalan = _prosesCekVoice;
    if (prosesBerjalan != null) {
      return prosesBerjalan;
    }

    final proses = _cekVoiceJepangInternal();
    _prosesCekVoice = proses;
    return proses.whenComplete(() {
      if (identical(_prosesCekVoice, proses)) {
        _prosesCekVoice = null;
      }
    });
  }

  Future<void> _cekVoiceJepangInternal() async {
    final inisialisasiBerjalan = _prosesInisialisasi;
    if (inisialisasiBerjalan != null) {
      await inisialisasiBerjalan;
    }
    if (_sudahDispose) {
      return;
    }
    _prosesInisialisasi = null;
    await inisialisasi();
  }

  Future<bool> bicaraJepang(
    String teks, {
    double? speechRate,
  }) async {
    if (_sudahDispose) {
      return false;
    }

    final teksBersih = teks.trim();
    if (teksBersih.isEmpty) {
      return false;
    }

    await inisialisasi();
    final instance = _tts;
    if (instance == null || _sudahDispose) {
      return false;
    }

    if (_statusVoice == StatusVoiceJepang.tidakTersedia ||
        _statusVoice == StatusVoiceJepang.gagalCek) {
      return false;
    }

    try {
      await instance.stop();

      if (speechRate != null) {
        final target = speechRate
            .clamp(AppConstants.minSpeechRate, AppConstants.maxSpeechRate)
            .toDouble();
        if (_kecepatanTerakhir != target) {
          await instance.setSpeechRate(target);
          _kecepatanTerakhir = target;
        }
      }

      await instance.setLanguage(AppConstants.ttsLanguageCode);
      await instance.speak(teksBersih);
      _pesanErrorTerakhir = null;
      return true;
    } catch (e) {
      _pesanErrorTerakhir = 'Gagal membacakan suara Jepang: $e';
      _kabariPendengar();
      return false;
    }
  }

  Future<void> berhenti() async {
    final instance = _tts;
    if (instance == null) {
      return;
    }
    try {
      await instance.stop();
    } catch (_) {}
  }

  void _kabariPendengar() {
    if (!_sudahDispose) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sudahDispose = true;
    final instance = _tts;
    _tts = null;
    if (instance != null) {
      instance.stop().catchError((_) {});
    }
    super.dispose();
  }
}