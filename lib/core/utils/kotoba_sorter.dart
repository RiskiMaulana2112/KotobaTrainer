import 'dart:math';

import '../../data/models/kotoba_entry.dart';
import 'kotoba_enums.dart';

class KotobaSorter {
  const KotobaSorter._();

  static List<KotobaEntry> urutkan(
    List<KotobaEntry> sumber,
    UrutanKotoba urutan, {
    Random? random,
  }) {
    final salinan = List<KotobaEntry>.from(sumber);

    switch (urutan) {
      case UrutanKotoba.sesuaiBab:
        return salinan;
      case UrutanKotoba.acak:
        salinan.shuffle(random ?? Random());
        return salinan;
      case UrutanKotoba.aZ:
        salinan.sort((a, b) {
          final bandingRomaji = a.kotoba.romaji.toLowerCase().compareTo(
            b.kotoba.romaji.toLowerCase(),
          );
          if (bandingRomaji != 0) {
            return bandingRomaji;
          }
          return a.kotoba.kana.compareTo(b.kotoba.kana);
        });
        return salinan;
    }
  }
}
