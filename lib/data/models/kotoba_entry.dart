import 'kotoba.dart';

/// Pasangan nomor bab dan kotoba agar kunci progres tetap valid
/// meskipun beberapa bab digabung dalam satu sesi latihan.
class KotobaEntry {
  final int nomorBab;
  final Kotoba kotoba;

  const KotobaEntry({required this.nomorBab, required this.kotoba});

  String get progressKey => kotoba.progressKey(nomorBab);
}
