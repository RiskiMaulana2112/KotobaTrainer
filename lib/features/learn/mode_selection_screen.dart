import 'package:material_ui/material_ui.dart';

import '../../core/navigation/app_route.dart';
import '../../core/theme/kotoba_colors.dart';
import '../../core/utils/kotoba_enums.dart';
import '../../core/widgets/app_badge.dart';
import '../../core/widgets/mode_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/staggered_entry.dart';
import '../../data/models/kotoba_entry.dart';
import '../flashcard/flashcard_screen.dart';
import '../multiple_choice/multiple_choice_screen.dart';
import '../typing/typing_screen.dart';
import '../widgets/aspect_pair_selector.dart';

class ModeSelectionScreen extends StatefulWidget {
  final String judulSesi;
  final String? subtitle;
  final List<KotobaEntry> daftarItem;
  final List<KotobaEntry> kolamPengecoh;
  final AspekKotoba aspekSoalAwal;
  final AspekKotoba aspekJawabanAwal;
  final bool tampilkanPengaturanAspek;

  const ModeSelectionScreen({
    super.key,
    required this.judulSesi,
    this.subtitle,
    required this.daftarItem,
    this.kolamPengecoh = const [],
    this.aspekSoalAwal = AspekKotoba.kana,
    this.aspekJawabanAwal = AspekKotoba.arti,
    this.tampilkanPengaturanAspek = true,
  });

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  late AspekKotoba _aspekSoal;
  late AspekKotoba _aspekJawaban;

  @override
  void initState() {
    super.initState();
    _aspekSoal = widget.aspekSoalAwal;
    _aspekJawaban = widget.aspekJawabanAwal;
    if (_aspekSoal == _aspekJawaban) {
      _aspekJawaban = _aspekSoal == AspekKotoba.arti
          ? AspekKotoba.kana
          : AspekKotoba.arti;
    }
  }

  void _pilihSoal(AspekKotoba soal) {
    setState(() {
      final lama = _aspekSoal;
      _aspekSoal = soal;
      if (_aspekJawaban == soal) _aspekJawaban = lama;
    });
  }

  void _pilihJawaban(AspekKotoba jawaban) {
    setState(() {
      final lama = _aspekJawaban;
      _aspekJawaban = jawaban;
      if (_aspekSoal == jawaban) _aspekSoal = lama;
    });
  }

  void _tukarAspek() {
    setState(() {
      final sementara = _aspekSoal;
      _aspekSoal = _aspekJawaban;
      _aspekJawaban = sementara;
    });
  }

  void _bukaMode(ModeLatihan mode) {
    final salinan = List<KotobaEntry>.from(widget.daftarItem);
    final kolam = widget.kolamPengecoh.isNotEmpty
        ? List<KotobaEntry>.from(widget.kolamPengecoh)
        : salinan;

    final Widget tujuan;
    switch (mode) {
      case ModeLatihan.flashcard:
        tujuan = FlashcardScreen(
          judulSesi: widget.judulSesi,
          daftarItem: salinan,
          aspekSoal: _aspekSoal,
          aspekJawaban: _aspekJawaban,
        );
      case ModeLatihan.mengetik:
        tujuan = TypingScreen(
          judulSesi: widget.judulSesi,
          daftarItem: salinan,
          aspekSoal: _aspekSoal,
          aspekJawaban: _aspekJawaban,
        );
      case ModeLatihan.pilihanGanda:
        tujuan = MultipleChoiceScreen(
          judulSesi: widget.judulSesi,
          daftarItem: salinan,
          aspekSoal: _aspekSoal,
          aspekJawaban: _aspekJawaban,
          kolamPengecoh: kolam,
        );
    }

    Navigator.of(context).push(AppRoute.ke<void>(tujuan));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kotobaColors = context.kotobaColors;
    final kosong = widget.daftarItem.isEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Mode Latihan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          StaggeredEntry(
            index: 0,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.judulSesi, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppBadge(
                          icon: Icons.layers_outlined,
                          label: '${widget.daftarItem.length} kotoba',
                          backgroundColor: colorScheme.primaryContainer,
                          foregroundColor: colorScheme.onPrimaryContainer,
                        ),
                        AppBadge(
                          icon: Icons.swap_horiz_rounded,
                          label: '${_aspekSoal.label} → ${_aspekJawaban.label}',
                        ),
                      ],
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (widget.tampilkanPengaturanAspek && !kosong) ...[
            const SizedBox(height: 16),
            StaggeredEntry(
              index: 1,
              child: AspectPairSelector(
                aspekSoal: _aspekSoal,
                aspekJawaban: _aspekJawaban,
                onPilihSoal: _pilihSoal,
                onPilihJawaban: _pilihJawaban,
                onTukar: _tukarAspek,
                previewKotoba: widget.daftarItem.first.kotoba,
              ),
            ),
          ],
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Mode Learn',
            subtitle: 'Pilih cara latihan yang paling nyaman sekarang.',
          ),
          const SizedBox(height: 16),
          StaggeredEntry(
            index: 2,
            child: ModeCard(
              icon: Icons.style_rounded,
              title: 'Flashcard',
              description: 'Balik kartu untuk menebak lalu nilai sendiri.',
              accentColor: colorScheme.primary,
              onTap: kosong ? null : () => _bukaMode(ModeLatihan.flashcard),
            ),
          ),
          const SizedBox(height: 16),
          StaggeredEntry(
            index: 3,
            child: ModeCard(
              icon: Icons.keyboard_rounded,
              title: 'Mengetik',
              description: 'Latih ingatan aktif dengan mengetik jawaban.',
              accentColor: kotobaColors.typingAccent,
              onTap: kosong ? null : () => _bukaMode(ModeLatihan.mengetik),
            ),
          ),
          const SizedBox(height: 24 - 8),
          StaggeredEntry(
            index: 4,
            child: ModeCard(
              icon: Icons.checklist_rounded,
              title: 'Pilihan Ganda',
              description: 'Pilih satu jawaban paling tepat dari empat opsi.',
              accentColor: kotobaColors.accent,
              onTap: kosong ? null : () => _bukaMode(ModeLatihan.pilihanGanda),
            ),
          ),
        ],
      ),
    );
  }
}