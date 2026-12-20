import 'dart:convert';

import '../models/bab.dart';
import '../models/kotoba.dart';

class FormatBabException implements Exception {
  final String message;

  const FormatBabException(this.message);

  @override
  String toString() => message;
}

class BabJsonValidator {
  const BabJsonValidator._();

  static Bab parseDanValidasi(
    String rawJson, {
    required SumberBab sumber,
    String? filePath,
  }) {
    if (rawJson.trim().isEmpty) {
      throw const FormatBabException('File JSON kosong.');
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException {
      throw const FormatBabException(
        'Format JSON tidak valid. Periksa tanda kurung, koma, atau tanda kutip.',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatBabException(
        'Struktur utama JSON harus berupa objek {...}.',
      );
    }

    final nomorBab = _validasiNomorBab(decoded);
    final judulBab = _validasiJudulBab(decoded);
    final daftarKotoba = _validasiDaftarKotoba(decoded);

    return Bab(
      nomor: nomorBab,
      judul: judulBab,
      kotoba: daftarKotoba,
      sumber: sumber,
      filePath: filePath,
    );
  }

  static int _validasiNomorBab(Map<String, dynamic> json) {
    if (!json.containsKey('bab') || json['bab'] == null) {
      throw const FormatBabException('Field "bab" tidak ditemukan.');
    }

    final dynamic nilai = json['bab'];
    if (nilai is! int || nilai < 1) {
      throw const FormatBabException(
        'Field "bab" harus berupa bilangan bulat minimal 1.',
      );
    }

    return nilai;
  }

  static String _validasiJudulBab(Map<String, dynamic> json) {
    if (!json.containsKey('judul') || json['judul'] == null) {
      throw const FormatBabException('Field "judul" tidak ditemukan.');
    }

    final dynamic nilai = json['judul'];
    if (nilai is! String) {
      throw const FormatBabException('Field "judul" harus berupa teks.');
    }

    final bersih = nilai.trim();
    if (bersih.isEmpty) {
      throw const FormatBabException('Field "judul" tidak boleh kosong.');
    }

    return bersih;
  }

  static List<Kotoba> _validasiDaftarKotoba(Map<String, dynamic> json) {
    if (!json.containsKey('kotoba') || json['kotoba'] == null) {
      throw const FormatBabException('Field "kotoba" tidak ditemukan.');
    }

    final dynamic nilai = json['kotoba'];
    if (nilai is! List<dynamic>) {
      throw const FormatBabException(
        'Field "kotoba" harus berupa daftar [...].',
      );
    }

    if (nilai.isEmpty) {
      throw const FormatBabException('Daftar kotoba tidak boleh kosong.');
    }

    final hasil = <Kotoba>[];
    final kunciTerpakai = <String, int>{};
    for (var i = 0; i < nilai.length; i++) {
      final kotoba = _validasiItemKotoba(nilai[i], i + 1);
      final kunci = '${kotoba.kana.toLowerCase()}:'
          '${kotoba.romaji.toLowerCase()}';
      final urutanLama = kunciTerpakai[kunci];
      if (urutanLama != null) {
        throw FormatBabException(
          'Kotoba ke-${i + 1} duplikat dengan kotoba ke-$urutanLama '
          '(kana "${kotoba.kana}", romaji "${kotoba.romaji}").',
        );
      }
      kunciTerpakai[kunci] = i + 1;
      hasil.add(kotoba);
    }
    return hasil;
  }

  static Kotoba _validasiItemKotoba(dynamic rawItem, int urutan) {
    if (rawItem is! Map<String, dynamic>) {
      throw FormatBabException('Kotoba ke-$urutan harus berupa objek {...}.');
    }

    final kana = _validasiFieldTeksWajib(rawItem, 'kana', urutan);
    final kanji = _validasiKanjiOpsional(rawItem, urutan);
    final romaji = _validasiFieldTeksWajib(rawItem, 'romaji', urutan);
    final arti = _validasiDaftarArti(rawItem, urutan);

    return Kotoba(
      kana: kana,
      kanji: kanji,
      romaji: romaji,
      arti: arti,
    );
  }

  static String _validasiFieldTeksWajib(
    Map<String, dynamic> item,
    String namaField,
    int urutan,
  ) {
    if (!item.containsKey(namaField) || item[namaField] == null) {
      throw FormatBabException(
        'Kotoba ke-$urutan tidak punya field $namaField.',
      );
    }

    final dynamic nilai = item[namaField];
    if (nilai is! String) {
      throw FormatBabException(
        'Field $namaField pada kotoba ke-$urutan harus berupa teks.',
      );
    }

    final bersih = nilai.trim();
    if (bersih.isEmpty) {
      throw FormatBabException(
        'Field $namaField pada kotoba ke-$urutan tidak boleh kosong.',
      );
    }

    return bersih;
  }

  static String? _validasiKanjiOpsional(
    Map<String, dynamic> item,
    int urutan,
  ) {
    if (!item.containsKey('kanji') || item['kanji'] == null) {
      return null;
    }

    final dynamic nilai = item['kanji'];
    if (nilai is! String) {
      throw FormatBabException(
        'Field kanji pada kotoba ke-$urutan harus berupa teks.',
      );
    }

    final bersih = nilai.trim();
    return bersih.isEmpty ? null : bersih;
  }

  static List<String> _validasiDaftarArti(
    Map<String, dynamic> item,
    int urutan,
  ) {
    if (!item.containsKey('arti') || item['arti'] == null) {
      throw FormatBabException('Kotoba ke-$urutan tidak punya field arti.');
    }

    final dynamic nilai = item['arti'];
    if (nilai is! List<dynamic>) {
      throw FormatBabException(
        'Field arti pada kotoba ke-$urutan harus berupa daftar teks [...].',
      );
    }

    if (nilai.isEmpty) {
      throw FormatBabException(
        'Field arti pada kotoba ke-$urutan tidak boleh kosong.',
      );
    }

    final hasil = <String>[];
    for (var j = 0; j < nilai.length; j++) {
      final dynamic elemen = nilai[j];
      if (elemen is! String) {
        throw FormatBabException(
          'Arti ke-${j + 1} pada kotoba ke-$urutan harus berupa teks.',
        );
      }

      final bersih = elemen.trim();
      if (bersih.isEmpty) {
        throw FormatBabException(
          'Arti ke-${j + 1} pada kotoba ke-$urutan tidak boleh kosong.',
        );
      }

      hasil.add(bersih);
    }

    return hasil;
  }
}