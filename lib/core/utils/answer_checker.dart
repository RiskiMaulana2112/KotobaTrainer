import '../../data/models/kotoba.dart';
import 'kotoba_enums.dart';
import 'romaji_utils.dart';

class AnswerChecker {
  const AnswerChecker._();

  static final RegExp _spasiGanda = RegExp(r'\s+');

  static bool cekJawaban({
    required String input,
    required Kotoba kotoba,
    required AspekKotoba aspekJawaban,
  }) {
    switch (aspekJawaban) {
      case AspekKotoba.romaji:
        return RomajiUtils.cocok(input, kotoba.romaji);
      case AspekKotoba.arti:
        final bersih = _normalisasiArti(input);
        if (bersih.isEmpty) {
          return false;
        }
        return kotoba.arti.any((opsi) => _normalisasiArti(opsi) == bersih);
      case AspekKotoba.kana:
        final bersih = input.trim();
        if (bersih.isEmpty) {
          return false;
        }
        return bersih == kotoba.kana.trim();
    }
  }

  static String _normalisasiArti(String teks) {
    return teks.trim().toLowerCase().replaceAll(_spasiGanda, ' ');
  }
}
