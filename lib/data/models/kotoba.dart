class Kotoba {
  final String kana;
  final String? kanji;
  final String romaji;
  final List<String> arti;

  Kotoba({
    required this.kana,
    this.kanji,
    required this.romaji,
    required List<String> arti,
  }) : arti = List.unmodifiable(arti);

  bool get hasKanji => kanji != null && kanji!.isNotEmpty;

  String get displayArti => arti.join(', ');

  /// Kunci stabil untuk menyimpan progres (favorit & hitungan salah)
  /// agar tidak tertukar bila urutan kotoba berubah.
  String progressKey(int nomorBab) => '$nomorBab:$kana:$romaji';

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'kana': kana,
      'romaji': romaji,
      'arti': arti,
    };
    if (hasKanji) {
      data['kanji'] = kanji;
    }
    return data;
  }
}
