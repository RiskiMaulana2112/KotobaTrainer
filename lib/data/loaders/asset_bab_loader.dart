import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../models/bab.dart';
import 'bab_json_validator.dart';

class HasilMuatAsset {
  final List<Bab> daftarBab;
  final List<String> daftarError;

  HasilMuatAsset({
    required List<Bab> daftarBab,
    required List<String> daftarError,
  })  : daftarBab = List.unmodifiable(daftarBab),
        daftarError = List.unmodifiable(daftarError);
}

class AssetBabLoader {
  const AssetBabLoader();

  Future<HasilMuatAsset> muatSemuaBabBawaan() async {
    final daftarBab = <Bab>[];
    final daftarError = <String>[];
    final nomorTerpakai = <int>{};
    final judulTerpakai = <String>{};

    final List<String> pathBab;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      pathBab = manifest.listAssets().where(_adalahFileBabBawaan).toList()
        ..sort();
    } catch (e) {
      daftarError.add('Gagal membaca daftar asset bab bawaan: $e');
      return HasilMuatAsset(daftarBab: daftarBab, daftarError: daftarError);
    }

    for (final path in pathBab) {
      try {
        final rawJson = await rootBundle.loadString(path);
        final bab = BabJsonValidator.parseDanValidasi(
          rawJson,
          sumber: SumberBab.bawaan,
        );

        final judulKunci = bab.judul.toLowerCase();
        if (nomorTerpakai.contains(bab.nomor)) {
          daftarError.add(
            '$path: Nomor bab ${bab.nomor} bentrok dengan bab bawaan lain.',
          );
          continue;
        }
        if (judulTerpakai.contains(judulKunci)) {
          daftarError.add(
            '$path: Judul "${bab.judul}" bentrok dengan bab bawaan lain.',
          );
          continue;
        }

        nomorTerpakai.add(bab.nomor);
        judulTerpakai.add(judulKunci);
        daftarBab.add(bab);
      } on FormatBabException catch (e) {
        daftarError.add('$path: ${e.message}');
      } catch (e) {
        daftarError.add('$path: Gagal memuat file ($e).');
      }
    }

    daftarBab.sort((a, b) => a.nomor.compareTo(b.nomor));

    return HasilMuatAsset(
      daftarBab: daftarBab,
      daftarError: daftarError,
    );
  }

  bool _adalahFileBabBawaan(String assetPath) {
    if (!assetPath.startsWith(AppConstants.builtInDataDir)) {
      return false;
    }

    final namaFile = assetPath.substring(AppConstants.builtInDataDir.length);
    if (namaFile.contains('/')) {
      return false;
    }

    return namaFile.startsWith(AppConstants.builtInBabPrefix) &&
        namaFile.endsWith(AppConstants.jsonExtension);
  }
}