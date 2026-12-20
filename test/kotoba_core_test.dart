import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:kotobatrainer/core/utils/answer_checker.dart';
import 'package:kotobatrainer/core/utils/kotoba_enums.dart';
import 'package:kotobatrainer/core/utils/kotoba_sorter.dart';
import 'package:kotobatrainer/core/utils/romaji_utils.dart';
import 'package:kotobatrainer/data/loaders/bab_json_validator.dart';
import 'package:kotobatrainer/data/models/bab.dart';
import 'package:kotobatrainer/data/models/kotoba_entry.dart';
import 'package:kotobatrainer/features/multiple_choice/multiple_choice_helper.dart';

Bab _buatBabContoh(int nomor, List daftarKotoba) {
  final raw = jsonEncode({
    'bab': nomor,
    'judul': 'Bab $nomor - Uji',
    'kotoba': daftarKotoba,
  });
  return BabJsonValidator.parseDanValidasi(raw, sumber: SumberBab.importLokal);
}

void main() {
  group('RomajiUtils', () {
    test('menyamakan varian konsonan setara', () {
      expect(RomajiUtils.cocok('si', 'shi'), isTrue);
      expect(RomajiUtils.cocok('ti', 'chi'), isTrue);
      expect(RomajiUtils.cocok('tu', 'tsu'), isTrue);
      expect(RomajiUtils.cocok('hu', 'fu'), isTrue);
      expect(RomajiUtils.cocok('zi', 'ji'), isTrue);
      expect(RomajiUtils.cocok('sya', 'sha'), isTrue);
      expect(RomajiUtils.cocok('syu', 'shu'), isTrue);
      expect(RomajiUtils.cocok('syo', 'sho'), isTrue);
      expect(RomajiUtils.cocok('tya', 'cha'), isTrue);
      expect(RomajiUtils.cocok('tyu', 'chu'), isTrue);
      expect(RomajiUtils.cocok('tyo', 'cho'), isTrue);
      expect(RomajiUtils.cocok('zya', 'ja'), isTrue);
      expect(RomajiUtils.cocok('jya', 'ja'), isTrue);
      expect(RomajiUtils.cocok('kotti', 'kocchi'), isTrue);
      expect(RomajiUtils.cocok('kotchi', 'kocchi'), isTrue);
      expect(RomajiUtils.cocok('mattya', 'maccha'), isTrue);
      expect(RomajiUtils.cocok('  SI  ', 'shi'), isTrue);
    });

    test('memisahkan vokal panjang secara ketat sesuai huruf', () {
      expect(RomajiUtils.cocok('gakkou', 'gakkou'), isTrue);
      expect(RomajiUtils.cocok('gakkoo', 'gakkou'), isFalse);
      expect(RomajiUtils.cocok('gakko', 'gakkou'), isFalse);

      expect(RomajiUtils.cocok('koohii', 'koohii'), isTrue);
      expect(RomajiUtils.cocok('kohii', 'koohii'), isFalse);
      expect(RomajiUtils.cocok('kohi', 'koohii'), isFalse);

      expect(RomajiUtils.cocok('sensee', 'sensei'), isFalse);
      expect(RomajiUtils.cocok('kuki', 'kuuki'), isFalse);
      expect(RomajiUtils.cocok('', 'taberu'), isFalse);
    });
  });

  group('AnswerChecker', () {
    final bab = _buatBabContoh(1, [
      {
        'kana': 'たべる',
        'kanji': '食べる',
        'romaji': 'taberu',
        'arti': ['makan', 'menyantap'],
      },
      {
        'kana': 'コーヒー',
        'romaji': 'koohii',
        'arti': ['kopi'],
      },
    ]);
    final taberu = bab.kotoba[0];
    final koohii = bab.kotoba[1];

    test('mencocokkan romaji, salah satu arti, dan kana eksak', () {
      expect(
        AnswerChecker.cekJawaban(
          input: 'TABERU',
          kotoba: taberu,
          aspekJawaban: AspekKotoba.romaji,
        ),
        isTrue,
      );
      expect(
        AnswerChecker.cekJawaban(
          input: '  menyantap ',
          kotoba: taberu,
          aspekJawaban: AspekKotoba.arti,
        ),
        isTrue,
      );
      expect(
        AnswerChecker.cekJawaban(
          input: 'minum',
          kotoba: taberu,
          aspekJawaban: AspekKotoba.arti,
        ),
        isFalse,
      );
      expect(
        AnswerChecker.cekJawaban(
          input: 'コーヒー',
          kotoba: koohii,
          aspekJawaban: AspekKotoba.kana,
        ),
        isTrue,
      );
      expect(
        AnswerChecker.cekJawaban(
          input: 'こーひー',
          kotoba: koohii,
          aspekJawaban: AspekKotoba.kana,
        ),
        isFalse,
      );
    });
  });

  group('KotobaSorter', () {
    final bab = _buatBabContoh(1, [
      {
        'kana': 'たべる',
        'romaji': 'taberu',
        'arti': ['makan'],
      },
      {
        'kana': 'いく',
        'romaji': 'iku',
        'arti': ['pergi'],
      },
      {
        'kana': 'あう',
        'romaji': 'au',
        'arti': ['bertemu'],
      },
    ]);
    final entries = bab.kotoba
        .map((k) => KotobaEntry(nomorBab: bab.nomor, kotoba: k))
        .toList();

    test('sesuaiBab menjaga urutan asli dan aZ mengurutkan romaji', () {
      final sesuai = KotobaSorter.urutkan(entries, UrutanKotoba.sesuaiBab);
      expect(sesuai.map((e) => e.kotoba.romaji).toList(), [
        'taberu',
        'iku',
        'au',
      ]);

      final az = KotobaSorter.urutkan(entries, UrutanKotoba.aZ);
      expect(az.map((e) => e.kotoba.romaji).toList(), ['au', 'iku', 'taberu']);

      final acak = KotobaSorter.urutkan(
        entries,
        UrutanKotoba.acak,
        random: Random(42),
      );
      expect(acak.length, 3);
      expect(entries.map((e) => e.kotoba.romaji).toList(), [
        'taberu',
        'iku',
        'au',
      ]);
    });
  });

  group('MultipleChoiceHelper', () {
    final bab1 = _buatBabContoh(1, [
      {
        'kana': 'たべる',
        'romaji': 'taberu',
        'arti': ['makan', 'menyantap'],
      },
      {
        'kana': 'しょくじ',
        'romaji': 'shokuji',
        'arti': ['menyantap', 'santapan'],
      },
      {
        'kana': 'のむ',
        'romaji': 'nomu',
        'arti': ['minum'],
      },
    ]);
    final bab2 = _buatBabContoh(2, [
      {
        'kana': 'みる',
        'romaji': 'miru',
        'arti': ['melihat'],
      },
      {
        'kana': 'きく',
        'romaji': 'kiku',
        'arti': ['mendengar'],
      },
    ]);

    final entryBab1 = bab1.kotoba
        .map((k) => KotobaEntry(nomorBab: bab1.nomor, kotoba: k))
        .toList();
    final entryBab2 = bab2.kotoba
        .map((k) => KotobaEntry(nomorBab: bab2.nomor, kotoba: k))
        .toList();

    test(
      'menghindari irisan arti target dan mengambil fallback kolam lain',
      () {
        final opsi = MultipleChoiceHelper.buatOpsi(
          target: entryBab1[0],
          kolamUtama: entryBab1,
          kolamTambahan: entryBab2,
          aspekJawaban: AspekKotoba.arti,
          random: Random(7),
        );

        expect(opsi.length, 4);
        expect(opsi.where((o) => o.isBenar).length, 1);
        expect(opsi.any((o) => o.entry.kotoba.kana == 'しょくじ'), isFalse);
        expect(opsi.map((o) => o.entry.progressKey).toSet().length, 4);
      },
    );

    test('mengembalikan kurang dari 4 opsi jika kolam unik terbatas', () {
      final opsi = MultipleChoiceHelper.buatOpsi(
        target: entryBab1[0],
        kolamUtama: [entryBab1[0], entryBab1[2]],
        aspekJawaban: AspekKotoba.romaji,
        random: Random(3),
      );

      expect(opsi.length, 2);
      expect(opsi.where((o) => o.isBenar).length, 1);
    });
  });

  group('BabJsonValidator', () {
    test('memparsing bab valid dengan atau tanpa kanji', () {
      final bab = _buatBabContoh(1, [
        {
          'kana': 'たべる',
          'kanji': '食べる',
          'romaji': 'taberu',
          'arti': ['makan'],
        },
        {
          'kana': 'パン',
          'romaji': 'pan',
          'arti': ['roti'],
        },
      ]);

      expect(bab.nomor, 1);
      expect(bab.kotoba.length, 2);
      expect(bab.kotoba[0].hasKanji, isTrue);
      expect(bab.kotoba[1].hasKanji, isFalse);
    });

    test('menolak JSON rusak, field hilang, dan list kosong', () {
      expect(
        () => BabJsonValidator.parseDanValidasi(
          '{bukan json',
          sumber: SumberBab.importLokal,
        ),
        throwsA(isA<FormatBabException>()),
      );

      expect(
        () => _buatBabContoh(2, [
          {
            'kana': 'みず',
            'arti': ['air'],
          },
        ]),
        throwsA(isA<FormatBabException>()),
      );

      expect(() => _buatBabContoh(3, []), throwsA(isA<FormatBabException>()));

      expect(
        () => _buatBabContoh(4, [
          {'kana': 'みず', 'romaji': 'mizu', 'arti': <String>[]},
        ]),
        throwsA(isA<FormatBabException>()),
      );

      expect(
        () => _buatBabContoh(5, [
          {'kana': 'みず', 'romaji': 'mizu', 'arti': ['air']},
          {'kana': 'みず', 'romaji': 'mizu', 'arti': ['air']},
        ]),
        throwsA(isA<FormatBabException>()),
      );
    });
  });
}
