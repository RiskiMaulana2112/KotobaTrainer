import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import '../constants/app_constants.dart';

class SoundService {
  AudioPlayer? _player;
  StreamSubscription<void>? _subscriptionAktif;
  Completer<void>? _completerAktif;
  String? _pesanErrorTerakhir;
  bool _sudahDispose = false;

  String? get pesanErrorTerakhir => _pesanErrorTerakhir;

  /// Memutar assets/sounds/correct.mp3 lalu menunggu sampai selesai (atau
  /// sampai batas [timeout]) agar tidak bertabrakan dengan fokus audio TTS.
  Future<void> putarEfekBenarDanTunggu({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (_sudahDispose) {
      return;
    }

    _pesanErrorTerakhir = null;
    await _batalkanPemutaranAktif();

    final player = _player ??= AudioPlayer();
    final completer = Completer<void>();
    _completerAktif = completer;

    try {
      // Gunakan PlayerMode.mediaPlayer agar event onPlayerComplete
      // konsisten terpanggil di Android sebelum TTS mulai berbicara.
      _subscriptionAktif = player.onPlayerComplete.listen((_) {
        if (!completer.isCompleted) {
          completer.complete();
        }
      });

      await player.play(
        AssetSource(AppConstants.correctSoundAsset),
        mode: PlayerMode.mediaPlayer,
      );
      await completer.future.timeout(timeout);
    } on TimeoutException {
      try {
        await player.stop();
      } catch (_) {}
    } catch (e) {
      _pesanErrorTerakhir = 'Gagal memutar efek suara "ting": $e';
    } finally {
      if (identical(_completerAktif, completer)) {
        await _subscriptionAktif?.cancel();
        _subscriptionAktif = null;
        _completerAktif = null;
      }
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  Future<void> berhenti() async {
    await _batalkanPemutaranAktif();
  }

  Future<void> _batalkanPemutaranAktif() async {
    final subscription = _subscriptionAktif;
    _subscriptionAktif = null;
    await subscription?.cancel();

    final completer = _completerAktif;
    _completerAktif = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }

    final player = _player;
    if (player != null) {
      try {
        await player.stop();
      } catch (_) {}
    }
  }

  void dispose() {
    _sudahDispose = true;
    final subscription = _subscriptionAktif;
    _subscriptionAktif = null;
    subscription?.cancel();

    final completer = _completerAktif;
    _completerAktif = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }

    final player = _player;
    _player = null;
    player?.dispose();
  }
}