import 'kotoba.dart';

enum SumberBab { bawaan, importLokal }

class Bab {
  final int nomor;
  final String judul;
  final List<Kotoba> kotoba;
  final SumberBab sumber;

  /// Terisi hanya untuk bab hasil import di folder dokumen aplikasi.
  final String? filePath;

  Bab({
    required this.nomor,
    required this.judul,
    required List<Kotoba> kotoba,
    required this.sumber,
    this.filePath,
  }) : kotoba = List.unmodifiable(kotoba);

  bool get isBawaan => sumber == SumberBab.bawaan;

  bool get isImport => sumber == SumberBab.importLokal;

  int get jumlahKotoba => kotoba.length;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'bab': nomor,
      'judul': judul,
      'kotoba': kotoba.map((item) => item.toJson()).toList(),
    };
  }
}
