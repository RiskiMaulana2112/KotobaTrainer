import '../../core/utils/kotoba_enums.dart';
import '../../data/models/kotoba_entry.dart';

class SessionResult {
  final String judulSesi;
  final ModeLatihan mode;
  final AspekKotoba aspekSoal;
  final AspekKotoba aspekJawaban;
  final int jumlahBenar;
  final int jumlahSalah;
  final List<KotobaEntry> daftarSalah;

  SessionResult({
    required this.judulSesi,
    required this.mode,
    required this.aspekSoal,
    required this.aspekJawaban,
    required this.jumlahBenar,
    required this.jumlahSalah,
    required List<KotobaEntry> daftarSalah,
  }) : daftarSalah = List.unmodifiable(daftarSalah);

  int get totalSoal => jumlahBenar + jumlahSalah;

  int get persentaseBenar {
    if (totalSoal == 0) {
      return 0;
    }
    return ((jumlahBenar / totalSoal) * 100).round();
  }
}