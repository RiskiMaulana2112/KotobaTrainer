import 'package:material_ui/material_ui.dart';

import '../../core/navigation/app_route.dart';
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
      AppRoute.ke<void>(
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
          AppRoute.ke<void>(
            FlashcardScreen(
              judulSesi: widget.judul,
              daftarItem: salinanUrut,
              aspekSoal: _aspekSoal,
              aspekJawaban: _aspekJawaban,
            ),
          ),
        );
      case ModeLatihan.mengetik:
        Navigator.of(context).push(
          AppRoute.ke<void>(
            TypingScreen(
              judulSesi: widget.judul,
              daftarItem: salinanUrut,
              aspekSoal: _aspekSoal,
              aspekJawaban: _aspekJawaban,
            ),
          ),
        );
      case ModeLatihan.pilihanGanda:
        Navigator.of(context).push(
          AppRoute.ke<void>(
            MultipleChoiceScreen(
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
      appBar: AppBar(title: Text(widget.judul)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.judul, style: textTheme.displaySmall),
          const SizedBox(height: 6),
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
          Card(
            color: colorScheme.secondary,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${_aspekSoal.label} → ${_aspekJawaban.label}',
                          style: textTheme.titleLarge?.copyWith(
                            color: colorScheme.surface,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tukar soal dan jawaban',
                        color: colorScheme.surface,
                        onPressed: () => _pilihSoal(_aspekJawaban),
                        icon: const Icon(Icons.swap_horiz),
                      ),
                    ],
                  ),
                  Text(
                    'Soal',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.surface,
                    ),
                  ),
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
                  Text(
                    'Jawaban',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.surface,
                    ),
                  ),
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
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Pilih mode', style: textTheme.titleLarge),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 680
                  ? 4
                  : constraints.maxWidth >= 300 &&
                        MediaQuery.textScalerOf(context).scale(16) < 22
                  ? 2
                  : 1;
              final modes = [
                _KartuModeLatihan(
                  icon: Icons.menu_book_outlined,
                  judul: 'Baca',
                  deskripsi: 'Daftar kotoba dan furigana',
                  background: colorScheme.surfaceContainerLowest,
                  foreground: colorScheme.onSurface,
                  onTap: _daftarUrut.isEmpty ? null : _bukaBaca,
                ),
                _KartuModeLatihan(
                  background: colorScheme.primary,
                  foreground: colorScheme.onPrimary,
                  icon: Icons.style_outlined,
                  judul: 'Flashcard',
                  deskripsi: 'Balik kartu dan nilai sendiri',
                  onTap: _daftarUrut.isEmpty
                      ? null
                      : () => _bukaModeLatihan(ModeLatihan.flashcard),
                ),
                _KartuModeLatihan(
                  background: colorScheme.tertiary,
                  foreground: colorScheme.onTertiary,
                  icon: Icons.keyboard_outlined,
                  judul: 'Mengetik',
                  deskripsi: 'Ketik jawaban (${_aspekJawaban.label})',
                  onTap: _daftarUrut.isEmpty
                      ? null
                      : () => _bukaModeLatihan(ModeLatihan.mengetik),
                ),
                _KartuModeLatihan(
                  background: colorScheme.onSurface,
                  foreground: colorScheme.surface,
                  icon: Icons.checklist_outlined,
                  judul: 'Pilihan Ganda',
                  deskripsi: 'Pilih jawaban yang tepat',
                  onTap: _daftarUrut.isEmpty
                      ? null
                      : () => _bukaModeLatihan(ModeLatihan.pilihanGanda),
                ),
              ];
              return Column(
                children: [
                  for (var i = 0; i < modes.length; i += columns)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var j = 0; j < columns; j++) ...[
                              if (j > 0) const SizedBox(width: 10),
                              Expanded(child: modes[i + j]),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _KartuModeLatihan extends StatelessWidget {
  final Color background;
  final Color foreground;
  final IconData icon;
  final String judul;
  final String deskripsi;
  final VoidCallback? onTap;

  const _KartuModeLatihan({
    required this.background,
    required this.foreground,
    required this.icon,
    required this.judul,
    required this.deskripsi,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: background,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground),
              const SizedBox(height: 18),
              Text(
                judul,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: foreground),
              ),
              const SizedBox(height: 4),
              Text(
                deskripsi,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
