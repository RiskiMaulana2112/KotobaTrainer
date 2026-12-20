import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class ProgressRepository extends ChangeNotifier {
  Set<String> _favoritKeys = <String>{};
  Map<String, int> _jumlahSalah = <String, int>{};
  bool _sudahDimuat = false;
  bool _sudahDispose = false;
  String? _pesanError;

  Set<String> get favoritKeys => Set.unmodifiable(_favoritKeys);

  Map<String, int> get jumlahSalah => Map.unmodifiable(_jumlahSalah);

  bool get sudahDimuat => _sudahDimuat;

  String? get pesanError => _pesanError;

  bool isFavorit(String progressKey) => _favoritKeys.contains(progressKey);

  int jumlahSalahUntuk(String progressKey) => _jumlahSalah[progressKey] ?? 0;

  Future<void> muatProgres() async {
    if (_sudahDispose) {
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      final listFavorit = prefs.getStringList(AppConstants.prefFavoritKeys);
      _favoritKeys = listFavorit != null ? listFavorit.toSet() : <String>{};

      final rawSalah = prefs.getString(AppConstants.prefJumlahSalah);
      _jumlahSalah = _parseMapSalah(rawSalah);
      _pesanError = null;
    } catch (e) {
      _pesanError = 'Gagal memuat progres lokal: $e';
    } finally {
      _sudahDimuat = true;
      _kabariPendengar();
    }
  }

  Future<void> toggleFavorit(String progressKey) async {
    if (_favoritKeys.contains(progressKey)) {
      _favoritKeys.remove(progressKey);
    } else {
      _favoritKeys.add(progressKey);
    }
    _kabariPendengar();
    await _simpanFavorit();
  }

  Future<void> catatSalah(String progressKey) async {
    _jumlahSalah[progressKey] = (_jumlahSalah[progressKey] ?? 0) + 1;
    _kabariPendengar();
    await _simpanSalah();
  }

  Future<void> hapusCatatanSalah(String progressKey) async {
    if (!_jumlahSalah.containsKey(progressKey)) {
      return;
    }
    _jumlahSalah.remove(progressKey);
    _kabariPendengar();
    await _simpanSalah();
  }

  Future<void> hapusSemuaCatatanSalah() async {
    if (_jumlahSalah.isEmpty) {
      return;
    }
    _jumlahSalah.clear();
    _kabariPendengar();
    await _simpanSalah();
  }

  Future<void> hapusProgresBab(int nomorBab) async {
    final prefix = '$nomorBab:';
    final favoritBerubah = _favoritKeys.length;
    _favoritKeys.removeWhere((key) => key.startsWith(prefix));
    final adaHapusFavorit = _favoritKeys.length != favoritBerubah;

    final salahBerubah = _jumlahSalah.length;
    _jumlahSalah.removeWhere((key, _) => key.startsWith(prefix));
    final adaHapusSalah = _jumlahSalah.length != salahBerubah;

    if (!adaHapusFavorit && !adaHapusSalah) {
      return;
    }

    _kabariPendengar();
    if (adaHapusFavorit) {
      await _simpanFavorit();
    }
    if (adaHapusSalah) {
      await _simpanSalah();
    }
  }

  Map<String, int> _parseMapSalah(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) {
      return <String, int>{};
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return <String, int>{};
      }

      final hasil = <String, int>{};
      decoded.forEach((key, value) {
        if (value is int && value > 0) {
          hasil[key] = value;
        }
      });
      return hasil;
    } on FormatException {
      return <String, int>{};
    }
  }

  Future<void> _simpanFavorit() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final daftarUrut = _favoritKeys.toList()..sort();
      await prefs.setStringList(AppConstants.prefFavoritKeys, daftarUrut);
      _pesanError = null;
    } catch (e) {
      _pesanError = 'Gagal menyimpan favorit: $e';
      _kabariPendengar();
    }
  }

  Future<void> _simpanSalah() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_jumlahSalah);
      await prefs.setString(AppConstants.prefJumlahSalah, encoded);
      _pesanError = null;
    } catch (e) {
      _pesanError = 'Gagal menyimpan catatan salah: $e';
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