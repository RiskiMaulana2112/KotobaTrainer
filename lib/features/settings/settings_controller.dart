import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class SettingsController extends ChangeNotifier {
  bool _autoPlayOnQuestion = true;
  bool _correctSoundEnabled = true;
  bool _speakOnCorrect = true;
  double _speechRate = AppConstants.defaultSpeechRate;
  bool _sudahDimuat = false;
  bool _sudahDispose = false;
  String? _pesanError;

  bool get autoPlayOnQuestion => _autoPlayOnQuestion;

  bool get correctSoundEnabled => _correctSoundEnabled;

  bool get speakOnCorrect => _speakOnCorrect;

  double get speechRate => _speechRate;

  bool get sudahDimuat => _sudahDimuat;

  String? get pesanError => _pesanError;

  Future<void> muatPengaturan() async {
    if (_sudahDispose) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      _autoPlayOnQuestion =
          prefs.getBool(AppConstants.prefAutoPlayOnQuestion) ?? true;
      _correctSoundEnabled =
          prefs.getBool(AppConstants.prefCorrectSoundEnabled) ?? true;
      _speakOnCorrect = prefs.getBool(AppConstants.prefSpeakOnCorrect) ?? true;

      final tersimpanRate = prefs.getDouble(AppConstants.prefSpeechRate);
      if (tersimpanRate != null) {
        _speechRate = tersimpanRate
            .clamp(AppConstants.minSpeechRate, AppConstants.maxSpeechRate)
            .toDouble();
      }
      _pesanError = null;
    } catch (e) {
      _pesanError = 'Gagal memuat pengaturan lokal: $e';
    } finally {
      _sudahDimuat = true;
      _kabariPendengar();
    }
  }

  Future<void> setAutoPlayOnQuestion(bool aktif) async {
    _autoPlayOnQuestion = aktif;
    _kabariPendengar();
    await _simpanBool(AppConstants.prefAutoPlayOnQuestion, aktif);
  }

  Future<void> setCorrectSoundEnabled(bool aktif) async {
    _correctSoundEnabled = aktif;
    _kabariPendengar();
    await _simpanBool(AppConstants.prefCorrectSoundEnabled, aktif);
  }

  Future<void> setSpeakOnCorrect(bool aktif) async {
    _speakOnCorrect = aktif;
    _kabariPendengar();
    await _simpanBool(AppConstants.prefSpeakOnCorrect, aktif);
  }

  Future<void> setSpeechRate(double rate) async {
    final bersih = rate
        .clamp(AppConstants.minSpeechRate, AppConstants.maxSpeechRate)
        .toDouble();
    _speechRate = bersih;
    _kabariPendengar();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(AppConstants.prefSpeechRate, bersih);
      _pesanError = null;
    } catch (e) {
      _pesanError = 'Gagal menyimpan kecepatan bicara: $e';
      _kabariPendengar();
    }
  }

  Future<void> _simpanBool(String kunci, bool nilai) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kunci, nilai);
      _pesanError = null;
    } catch (e) {
      _pesanError = 'Gagal menyimpan pengaturan: $e';
      _kabariPendengar();
    }
  }

  void _kabariPendengar() {
    if (!_sudahDispose) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _sudahDispose = true;
    super.dispose();
  }
}
