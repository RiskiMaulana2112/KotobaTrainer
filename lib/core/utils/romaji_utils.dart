class RomajiUtils {
  const RomajiUtils._();

  static final RegExp _spasiGanda = RegExp(r'\s+');

  /// Menormalisasi romaji dengan menyamakan ejaan konsonan setara
  /// (shi/si, chi/ti, tsu/tu, fu/hu, ji/zi, sha/sya, shu/syu, sho/syo,
  /// cha/tya, chu/tyu, cho/tyo, ja/zya/jya, ju/zyu/jyu, jo/zyo/jyo, tch/cch).
  ///
  /// Vokal panjang TIDAK dipendekkan dan TIDAK disamakan lintas huruf:
  /// ou != oo != o, uu != u, aa != a, ii != i, ee != ei != e.
  static String normalisasi(String input) {
    var teks = input.trim().toLowerCase().replaceAll(_spasiGanda, ' ');

    // Pola 3 huruf wajib diproses lebih dulu agar tidak terpotong pola 2 huruf.
    teks = teks
        .replaceAll('sya', 'sha')
        .replaceAll('syu', 'shu')
        .replaceAll('syo', 'sho')
        .replaceAll('tya', 'cha')
        .replaceAll('tyu', 'chu')
        .replaceAll('tyo', 'cho')
        .replaceAll('jya', 'ja')
        .replaceAll('zya', 'ja')
        .replaceAll('jyu', 'ju')
        .replaceAll('zyu', 'ju')
        .replaceAll('jyo', 'jo')
        .replaceAll('zyo', 'jo');

    // Pola 2 huruf.
    teks = teks
        .replaceAll('si', 'shi')
        .replaceAll('ti', 'chi')
        .replaceAll('tu', 'tsu')
        .replaceAll('hu', 'fu')
        .replaceAll('zi', 'ji');

    // Menyamakan konsonan ganda seperti kotti -> kotchi -> kocchi
    // dan mattya -> matcha -> maccha.
    teks = teks.replaceAll('tch', 'cch');

    return teks;
  }

  static bool cocok(String jawabanUser, String kunciRomaji) {
    final bersihUser = normalisasi(jawabanUser);
    if (bersihUser.isEmpty) {
      return false;
    }
    return bersihUser == normalisasi(kunciRomaji);
  }
}
