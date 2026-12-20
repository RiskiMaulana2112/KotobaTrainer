enum UrutanKotoba {
  sesuaiBab('Sesuai bab'),
  acak('Acak'),
  aZ('A-Z');

  final String label;

  const UrutanKotoba(this.label);
}

enum AspekKotoba {
  kana('Kana'),
  romaji('Romaji'),
  arti('Arti');

  final String label;

  const AspekKotoba(this.label);
}

enum ModeLatihan {
  flashcard('Flashcard'),
  mengetik('Mengetik'),
  pilihanGanda('Pilihan Ganda');

  final String label;

  const ModeLatihan(this.label);
}
