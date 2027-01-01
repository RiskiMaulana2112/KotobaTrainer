/// Rating yang dipilih pengguna setelah meninjau sebuah item.
///
/// Setiap rating dipetakan ke skor kualitas SM-2 (0–5). Mapping ini mengikuti
/// semantik asli SM-2:
///
/// | Rating  | Quality | Arti SM-2                                    | Lulus? |
/// |---------|---------|----------------------------------------------|--------|
/// | `again` | 0       | Salah total / lupa sama sekali               | tidak  |
/// | `hard`  | 3       | Benar tapi dengan kesulitan serius           | ya     |
/// | `good`  | 4       | Benar setelah ragu                           | ya     |
/// | `easy`  | 5       | Benar sempurna, tanpa ragu                   | ya     |
///
/// Ambang lulus SM-2 adalah `quality >= 3`, sehingga `again` adalah satu-satunya
/// rating yang mereset repetisi.
///
/// Catatan sesi (langkah 7 SM-2): item yang dinilai di bawah 4 (`again` dan
/// `hard`) harus diulang pada sesi hari yang sama sampai memperoleh nilai
/// minimal 4 (`good`/`easy`). Penanganan sesi itu **belum** diimplementasikan
/// di Phase 1A; akan masuk Phase 1B. Gunakan [needsSameSessionRepeat] sebagai
/// penanda kebijakan tersebut.
enum SrsRating {
  again(0),
  hard(3),
  good(4),
  easy(5);

  /// Skor kualitas SM-2 (0–5).
  final int quality;

  const SrsRating(this.quality);

  /// Review dianggap berhasil bila kualitas >= 3 (aturan standar SM-2).
  bool get isSuccessful => quality >= 3;

  /// Apakah item perlu diulang pada sesi yang sama (kualitas < 4).
  bool get needsSameSessionRepeat => quality < 4;
}
