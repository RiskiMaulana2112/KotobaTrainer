import 'dart:math';

import '../../core/utils/kotoba_enums.dart';
import '../../core/utils/romaji_utils.dart';
import '../../data/models/kotoba_entry.dart';

class PilihanGandaOpsi {
  final KotobaEntry entry;
  final bool isBenar;

  const PilihanGandaOpsi({required this.entry, required this.isBenar});
}

class MultipleChoiceHelper {
  const MultipleChoiceHelper._();

  static final RegExp _spasiGanda = RegExp(r'\s+');

  /// Menyusun hingga [jumlahOpsi] pilihan unik (1 benar + pengecoh).
  /// Urutan prioritas sumber pengecoh:
  /// 1. [kolamUtama] (daftar soal sesi saat ini),
  /// 2. [kolamPengecoh] (mis. seluruh kotoba bab asli saat mode ulangi),
  /// 3. [kolamTambahan] (bab lain bila masih kurang dari 4 opsi unik).
  static List<PilihanGandaOpsi> buatOpsi({
    required KotobaEntry target,
    required List<KotobaEntry> kolamUtama,
    List<KotobaEntry> kolamPengecoh = const [],
    List<KotobaEntry> kolamTambahan = const [],
    required AspekKotoba aspekJawaban,
    int jumlahOpsi = 4,
    Random? random,
  }) {
    final rng = random ?? Random();
    final opsi = <PilihanGandaOpsi>[
      PilihanGandaOpsi(entry: target, isBenar: true),
    ];

    final keyTerpakai = <String>{target.progressKey};
    final labelTerpakai = <String>{_kunciLabel(target, aspekJawaban)};
    final artiTarget = aspekJawaban == AspekKotoba.arti
        ? _kunciArti(target)
        : <String>{};

    void tambahDariKolam(List<KotobaEntry> kolam) {
      if (opsi.length >= jumlahOpsi || kolam.isEmpty) {
        return;
      }

      final kandidatList = List<KotobaEntry>.from(kolam)..shuffle(rng);
      for (final kandidat in kandidatList) {
        if (opsi.length >= jumlahOpsi) {
          break;
        }
        if (keyTerpakai.contains(kandidat.progressKey)) {
          continue;
        }

        if (aspekJawaban == AspekKotoba.arti) {
          final artiKandidat = _kunciArti(kandidat);
          if (artiKandidat.intersection(artiTarget).isNotEmpty) {
            continue;
          }
        }

        final labelKandidat = _kunciLabel(kandidat, aspekJawaban);
        if (labelKandidat.isEmpty || labelTerpakai.contains(labelKandidat)) {
          continue;
        }

        keyTerpakai.add(kandidat.progressKey);
        labelTerpakai.add(labelKandidat);
        opsi.add(PilihanGandaOpsi(entry: kandidat, isBenar: false));
      }
    }

    tambahDariKolam(kolamUtama);
    tambahDariKolam(kolamPengecoh);
    tambahDariKolam(kolamTambahan);

    opsi.shuffle(rng);
    return List.unmodifiable(opsi);
  }

  static String _kunciLabel(KotobaEntry entry, AspekKotoba aspek) {
    switch (aspek) {
      case AspekKotoba.kana:
        return entry.kotoba.kana.trim();
      case AspekKotoba.romaji:
        return RomajiUtils.normalisasi(entry.kotoba.romaji);
      case AspekKotoba.arti:
        return _normalisasiArti(entry.kotoba.displayArti);
    }
  }

  static Set<String> _kunciArti(KotobaEntry entry) {
    return entry.kotoba.arti
        .map(_normalisasiArti)
        .where((teks) => teks.isNotEmpty)
        .toSet();
  }

  static String _normalisasiArti(String teks) {
    return teks.trim().toLowerCase().replaceAll(_spasiGanda, ' ');
  }
}
