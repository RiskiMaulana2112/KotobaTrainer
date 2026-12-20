import 'package:material_ui/material_ui.dart';

import '../../core/utils/kotoba_enums.dart';
import '../../core/utils/kotoba_sorter.dart';
import '../../data/models/kotoba_entry.dart';
import '../flashcard/flashcard_screen.dart';
import '../multiple_choice/multiple_choice_screen.dart';
import '../typing/typing_screen.dart';
import 'read_screen.dart';

/// Layar pengaturan sesi (urutan, baca, Soal -> Jawaban, dan 3 mode Learn)
/// untuk daftar kotoba gabungan atau hasil filter Review (Favorit/Salah).
class CustomSessionScreen extends StatefulWidget {
  final String judul;
  final String subtitle;
  final List<KotobaEntry> daftarItem;
  final List<KotobaEntry> kolamPengecoh;

  const CustomSessionScreen({
    super.key,
    required this.judul,
    required this.subtitle,
    required this.daftarItem,
    this.kolamPengecoh = const [],
  });

  @override
  State<CustomSessionScreen> createState() => _CustomSessionScreenState();
}

class _CustomSessionScreenState extends State<CustomSessionScreen> {
  late final List<KotobaEntry> _semuaEntry;
  late List<KotobaEntry> _daftarUrut;

  UrutanKotoba _urutan = UrutanKotoba.sesuaiBab;
  AspekKotoba _aspekSoal = AspekKotoba.kana;
  AspekKotoba _aspekJawaban = AspekKotoba.arti;

  @override
  void initState() {
    super.initState();
    _semuaEntry = List<KotobaEntry>.from(widget.daftarItem, growable: false);
    _daftarUrut = KotobaSorter.urutkan(_semuaEntry, _urutan);
  }

  void _pilihUrutan(UrutanKotoba urutan) {
    setState(() {
      _urutan = urutan;
      _daftarUrut = KotobaSorter.urutkan(_semuaEntry, urutan);
    });
  }

  void _pilihSoal(AspekKotoba soal) {
    setState(() {
      final soalLama = _aspekSoal;
      _aspekSoal = soal;
      if (_aspekJawaban == soal) {
        _aspekJawaban = soalLama;
      }
    });
  }

  void _pilihJawaban(AspekKotoba jawaban) {
    setState(() {
      final jawabanLama = _aspekJawaban;
      _aspekJawaban = jawaban;
      if (_aspekSoal == jawaban) {
        _aspekSoal = jawabanLama;
      }
    });
  }

  void _bukaBaca() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ReadScreen(judul: widget.judul, daftarItem: _daftarUrut),
      ),
    );
  }

  void _bukaModeLatihan(ModeLatihan mode) {
    final salinanUrut = List<KotobaEntry>.from(_daftarUrut);
    final kolam = widget.kolamPengecoh.isNotEmpty
        ? List<KotobaEntry>.from(widget.kolamPengecoh)
        : List<KotobaEntry>.from(_semuaEntry);

    switch (mode) {
      case ModeLatihan.flashcard:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FlashcardScreen(
              judulSesi: widget.judul,
              daftarItem: salinanUrut,
              aspekSoal: _aspekSoal,
              aspekJawaban: _aspekJawaban,
            ),
          ),
        );
      case ModeLatihan.mengetik:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TypingScreen(
              judulSesi: widget.judul,
              daftarItem: salinanUrut,
              aspekSoal: _aspekSoal,
              aspekJawaban: _aspekJawaban,
            ),
          ),
        );
      case ModeLatihan.pilihanGanda:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MultipleChoiceScreen(
              judulSesi: widget.judul,
              daftarItem: salinanUrut,
              aspekSoal: _aspekSoal,
              aspekJawaban: _aspekJawaban,
              kolamPengecoh: kolam,
            ),
          ),
        );
    }
  }

  String _keteranganUrutan() {
    switch (_urutan) {
      case UrutanKotoba.sesuaiBab:
        return 'Sesuai urutan daftar yang dipilih.';
      case UrutanKotoba.acak:
        return 'Urutan diacak untuk sesi ini. Ketuk "Acak" lagi untuk mengacak ulang.';
      case UrutanKotoba.aZ:
        return 'Diurutkan A-Z berdasarkan romaji.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.judul),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            widget.subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Urutan kotoba', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final opsi in UrutanKotoba.values)
                        ChoiceChip(
                          label: Text(opsi.label),
                          selected: _urutan == opsi,
                          onSelected: (_) => _pilihUrutan(opsi),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _keteranganUrutan(),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _daftarUrut.isEmpty ? null : _bukaBaca,
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Baca'),
            ),
          ),
          const SizedBox(height: 24),
          Text('Learn', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilihan hafalan (Soal → Jawaban)',
                    style: textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  Text('Soal', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final aspek in AspekKotoba.values)
                        ChoiceChip(
                          label: Text(aspek.label),
                          selected: _aspekSoal == aspek,
                          onSelected: (_) => _pilihSoal(aspek),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Jawaban', style: textTheme.labelMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final aspek in AspekKotoba.values)
                        ChoiceChip(
                          label: Text(aspek.label),
                          selected: _aspekJawaban == aspek,
                          onSelected: (_) => _pilihJawaban(aspek),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Aktif: ${_aspekSoal.label} →${_aspekJawaban.label}. '
                    'Soal dan jawaban tidak boleh sama. Kanji ditampilkan '
                    'sebagai info tambahan bila ada.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _KartuMode(
            icon: Icons.style_outlined,
            judul: 'Flashcard',
            deskripsi: 'Kartu bisa dibalik, lalu pilih "Hafal" atau "Belum".',
            onTap: _daftarUrut.isEmpty
                ? null
                : () => _bukaModeLatihan(ModeLatihan.flashcard),
          ),
          _KartuMode(
            icon: Icons.keyboard_outlined,
            judul: 'Mengetik',
            deskripsi: 'Ketik jawaban sesuai pilihan (${_aspekJawaban.label}).',
            onTap: _daftarUrut.isEmpty
                ? null
                : () => _bukaModeLatihan(ModeLatihan.mengetik),
          ),
          _KartuMode(
            icon: Icons.checklist_outlined,
            judul: 'Pilihan Ganda',
            deskripsi: 'Pilih 1 jawaban benar dari 4 opsi.',
            onTap: _daftarUrut.isEmpty
                ? null
                : () => _bukaModeLatihan(ModeLatihan.pilihanGanda),
          ),
        ],
      ),
    );
  }
}

class _KartuMode extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String deskripsi;
  final VoidCallback? onTap;

  const _KartuMode({
    required this.icon,
    required this.judul,
    required this.deskripsi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(judul),
        subtitle: Text(deskripsi),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
