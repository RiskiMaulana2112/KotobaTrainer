import 'package:flutter/foundation.dart';

import '../loaders/asset_bab_loader.dart';
import '../loaders/bab_json_validator.dart';
import '../loaders/local_bab_storage.dart';
import '../models/bab.dart';

class BabRepository extends ChangeNotifier {
  final AssetBabLoader _assetBabLoader;
  final LocalBabStorage _localBabStorage;

  List<Bab> _daftarBab = const [];
  List<String> _daftarError = const [];
  bool _sedangMemuat = false;
  bool _sudahDimuat = false;
  bool _sudahDispose = false;
  Future<void>? _prosesMuat;

  BabRepository({
    this._assetBabLoader = const AssetBabLoader(),
    this._localBabStorage = const LocalBabStorage(),
  });

  List<Bab> get daftarBab => List.unmodifiable(_daftarBab);

  List<String> get daftarError => List.unmodifiable(_daftarError);

  bool get sedangMemuat => _sedangMemuat;

  bool get sudahDimuat => _sudahDimuat;

  @override
  void dispose() {
    _sudahDispose = true;
    super.dispose();
  }

  Future<void> muatSemuaBab() {
    final prosesBerjalan = _prosesMuat;
    if (prosesBerjalan != null) {
      return prosesBerjalan;
    }

    final proses = _muatSemuaBabInternal();
    _prosesMuat = proses;
    return proses.whenComplete(() {
      if (identical(_prosesMuat, proses)) {
        _prosesMuat = null;
      }
    });
  }

  Future<void> _muatSemuaBabInternal() async {
    _sedangMemuat = true;
    _kabariPendengar();

    try {
      final hasilAsset = await _assetBabLoader.muatSemuaBabBawaan();
      final hasilLocal = await _localBabStorage.muatSemuaBabImport();

      final gabungan = <Bab>[];
      final daftarError = <String>[
        ...hasilAsset.daftarError,
        ...hasilLocal.daftarError,
      ];
      final nomorTerpakai = <int, Bab>{};
      final judulTerpakai = <String, Bab>{};

      for (final bab in hasilAsset.daftarBab) {
        nomorTerpakai[bab.nomor] = bab;
        judulTerpakai[bab.judul.toLowerCase()] = bab;
        gabungan.add(bab);
      }

      for (final bab in hasilLocal.daftarBab) {
        final judulKunci = bab.judul.toLowerCase();
        final bentrokNomor = nomorTerpakai[bab.nomor];
        if (bentrokNomor != null) {
          daftarError.add(
            'Bab import "${bab.judul}" tidak dimuat karena nomor bab '
            '${bab.nomor} sudah dipakai oleh "${bentrokNomor.judul}".',
          );
          continue;
        }

        final bentrokJudul = judulTerpakai[judulKunci];
        if (bentrokJudul != null) {
          daftarError.add(
            'Bab import "${bab.judul}" tidak dimuat karena judul tersebut '
            'sudah dipakai oleh Bab ${bentrokJudul.nomor}.',
          );
          continue;
        }

        nomorTerpakai[bab.nomor] = bab;
        judulTerpakai[judulKunci] = bab;
        gabungan.add(bab);
      }

      gabungan.sort((a, b) => a.nomor.compareTo(b.nomor));

      _daftarBab = gabungan;
      _daftarError = daftarError;
    } finally {
      _sedangMemuat = false;
      _sudahDimuat = true;
      _kabariPendengar();
    }
  }

  /// Mengembalikan pesan penolakan jika nomor bab atau judul sudah ada.
  /// Mengembalikan null jika aman untuk diimport.
  String? cekDuplikat(Bab calonBab) {
    final judulCalon = calonBab.judul.toLowerCase();

    for (final bab in _daftarBab) {
      final labelSumber = bab.isImport ? 'bab import' : 'bab bawaan';

      if (bab.nomor == calonBab.nomor) {
        return 'Nomor bab ${calonBab.nomor} sudah ada ($labelSumber: '
            '"${bab.judul}"). Import ditolak karena bab duplikat tidak diizinkan.';
      }

      if (bab.judul.toLowerCase() == judulCalon) {
        return 'Judul "${calonBab.judul}" sudah dipakai oleh Bab ${bab.nomor} '
            '($labelSumber). Import ditolak karena nama bab sudah ada.';
      }
    }

    return null;
  }

  Future<Bab> simpanBabImport(Bab calonBab) async {
    final pesanDuplikat = cekDuplikat(calonBab);
    if (pesanDuplikat != null) {
      throw FormatBabException(pesanDuplikat);
    }

    final babTersimpan = await _localBabStorage.simpanBab(calonBab);
    final daftarBaru = List<Bab>.from(_daftarBab)
      ..add(babTersimpan)
      ..sort((a, b) => a.nomor.compareTo(b.nomor));

    _daftarBab = daftarBaru;
    _kabariPendengar();

    return babTersimpan;
  }

  Future<void> hapusBabImport(Bab bab) async {
    if (!bab.isImport || bab.filePath == null) {
      throw const FormatBabException('Hanya bab hasil import yang bisa dihapus.');
    }

    await _localBabStorage.hapusFileBab(bab.filePath!);
    _daftarBab = _daftarBab
        .where((item) => item.filePath != bab.filePath)
        .toList();
    _kabariPendengar();
  }

  void _kabariPendengar() {
    if (!_sudahDispose) {
      notifyListeners();
    }
  }
}