import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/kotoba_colors.dart';
import '../../core/tts/tts_service.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/bab_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../chapter/custom_session_screen.dart';
import '../chapter/furigana_text.dart';
import '../settings/settings_controller.dart';

class _ItemReview {
  final KotobaEntry entry;
  final int jumlahSalah;
  final bool isFavorit;

  const _ItemReview({
    required this.entry,
    required this.jumlahSalah,
    required this.isFavorit,
  });
}

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final TtsService _ttsService;

  @override
  void initState() {
    super.initState();
    _ttsService = context.read<TtsService>();
  }

  @override
  void dispose() {
    _ttsService.berhenti();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final babRepo = context.watch<BabRepository>();
    final progress = context.watch<ProgressRepository>();
    final colorScheme = Theme.of(context).colorScheme;

    final semuaEntry = <KotobaEntry>[];
    final keysTermuat = <String>{};
    final daftarFavorit = <_ItemReview>[];
    final daftarSalah = <_ItemReview>[];

    for (final bab in babRepo.daftarBab) {
      for (final kotoba in bab.kotoba) {
        final entry = KotobaEntry(nomorBab: bab.nomor, kotoba: kotoba);
        final key = entry.progressKey;
        semuaEntry.add(entry);
        keysTermuat.add(key);

        final isFav = progress.isFavorit(key);
        final salah = progress.jumlahSalahUntuk(key);
        final item = _ItemReview(
          entry: entry,
          jumlahSalah: salah,
          isFavorit: isFav,
        );

        if (isFav) {
          daftarFavorit.add(item);
        }
        if (salah > 0) {
          daftarSalah.add(item);
        }
      }
    }

    daftarSalah.sort((a, b) {
      final bandingSalah = b.jumlahSalah.compareTo(a.jumlahSalah);
      if (bandingSalah != 0) {
        return bandingSalah;
      }
      final bandingBab = a.entry.nomorBab.compareTo(b.entry.nomorBab);
      if (bandingBab != 0) {
        return bandingBab;
      }
      return a.entry.kotoba.romaji.toLowerCase().compareTo(
        b.entry.kotoba.romaji.toLowerCase(),
      );
    });

    final orphanFavorit = progress.favoritKeys
        .where((key) => !keysTermuat.contains(key))
        .length;
    final orphanSalah = progress.jumlahSalah.keys
        .where((key) => !keysTermuat.contains(key))
        .length;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Review'),
          backgroundColor: colorScheme.inversePrimary,
          bottom: TabBar(
            tabs: [
              Tab(text: 'Favorit (${daftarFavorit.length})'),
              Tab(text: 'Salah (${daftarSalah.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTabFavorit(
              context: context,
              daftarFavorit: daftarFavorit,
              semuaEntry: semuaEntry,
              orphanCount: orphanFavorit,
              progress: progress,
            ),
            _buildTabSalah(
              context: context,
              daftarSalah: daftarSalah,
              semuaEntry: semuaEntry,
              orphanCount: orphanSalah,
              progress: progress,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabFavorit({
    required BuildContext context,
    required List<_ItemReview> daftarFavorit,
    required List<KotobaEntry> semuaEntry,
    required int orphanCount,
    required ProgressRepository progress,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        if (orphanCount > 0)
          _BannerOrphan(
            pesan:
                '$orphanCount favorit berasal dari bab yang tidak termuat '
                'dan disembunyikan.',
          ),
        Expanded(
          child: daftarFavorit.isEmpty
              ? const _TampilanKosongReview(
                  ikon: Icons.star_border,
                  judul: 'Belum ada kotoba favorit',
                  pesan:
                      'Ketuk ikon bintang di halaman Baca atau saat '
                      'latihan untuk menandai kotoba sulit.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftarFavorit.length,
                  itemBuilder: (context, index) {
                    final item = daftarFavorit[index];
                    return _KartuReview(
                      item: item,
                      onTekanSuara: () => _putarSuara(item.entry.kotoba.kana),
                      onToggleFavorit: () =>
                          progress.toggleFavorit(item.entry.progressKey),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: FilledButton.icon(
              onPressed: daftarFavorit.isEmpty
                  ? null
                  : () => _bukaSesi(
                      judul: 'Favorit',
                      subtitle: '${daftarFavorit.length} kotoba favorit',
                      daftarItem: daftarFavorit.map((i) => i.entry).toList(),
                      kolamPengecoh: semuaEntry,
                    ),
              icon: const Icon(Icons.play_arrow),
              label: Text('Baca & Latih Favorit (${daftarFavorit.length})'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabSalah({
    required BuildContext context,
    required List<_ItemReview> daftarSalah,
    required List<KotobaEntry> semuaEntry,
    required int orphanCount,
    required ProgressRepository progress,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final adaDataSalah = daftarSalah.isNotEmpty || orphanCount > 0;

    return Column(
      children: [
        if (adaDataSalah)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Urut dari kesalahan terbanyak.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                  onPressed: () => _konfirmasiResetSalah(progress),
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: const Text('Reset Semua'),
                ),
              ],
            ),
          ),
        if (orphanCount > 0)
          _BannerOrphan(
            pesan:
                '$orphanCount catatan salah berasal dari bab yang tidak '
                'termuat dan disembunyikan.',
          ),
        Expanded(
          child: daftarSalah.isEmpty
              ? const _TampilanKosongReview(
                  ikon: Icons.check_circle_outline,
                  judul: 'Belum ada catatan kotoba salah',
                  pesan:
                      'Kotoba yang ditandai "Belum" di Flashcard atau '
                      'salah di Mengetik / Pilihan Ganda akan muncul di sini.',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: daftarSalah.length,
                  itemBuilder: (context, index) {
                    final item = daftarSalah[index];
                    return _KartuReview(
                      item: item,
                      onTekanSuara: () => _putarSuara(item.entry.kotoba.kana),
                      onToggleFavorit: () =>
                          progress.toggleFavorit(item.entry.progressKey),
                      onHapusSalah: () =>
                          progress.hapusCatatanSalah(item.entry.progressKey),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerLow,
              border: Border(
                top: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: FilledButton.icon(
              onPressed: daftarSalah.isEmpty
                  ? null
                  : () => _bukaSesi(
                      judul: 'Kotoba Salah',
                      subtitle:
                          '${daftarSalah.length} kotoba yang pernah salah',
                      daftarItem: daftarSalah.map((i) => i.entry).toList(),
                      kolamPengecoh: semuaEntry,
                    ),
              icon: const Icon(Icons.refresh),
              label: Text('Baca & Latih yang Salah (${daftarSalah.length})'),
            ),
          ),
        ),
      ],
    );
  }

  void _bukaSesi({
    required String judul,
    required String subtitle,
    required List<KotobaEntry> daftarItem,
    required List<KotobaEntry> kolamPengecoh,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CustomSessionScreen(
          judul: judul,
          subtitle: subtitle,
          daftarItem: daftarItem,
          kolamPengecoh: kolamPengecoh,
        ),
      ),
    );
  }

  Future<void> _konfirmasiResetSalah(ProgressRepository progress) async {
    final setuju =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            final colorScheme = Theme.of(dialogContext).colorScheme;
            return AlertDialog(
              title: const Text('Reset semua catatan salah?'),
              content: const SingleChildScrollView(
                child: Text(
                  'Seluruh riwayat jumlah salah (termasuk catatan dari bab '
                  'yang tidak termuat, jika ada) akan dihapus. Tanda bintang '
                  'favorit tidak ikut terhapus.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Reset'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!setuju || !mounted) {
      return;
    }

    await progress.hapusSemuaCatatanSalah();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua catatan salah telah direset.')),
    );
  }

  Future<void> _putarSuara(String kana) async {
    final settings = context.read<SettingsController>();
    final berhasil = await _ttsService.bicaraJepang(
      kana,
      speechRate: settings.speechRate,
    );

    if (!mounted || berhasil) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _ttsService.pesanErrorTerakhir ??
              'Voice Jepang belum tersedia. Cek menu Pengaturan.',
        ),
      ),
    );
  }
}

class _KartuReview extends StatelessWidget {
  final _ItemReview item;
  final VoidCallback onTekanSuara;
  final VoidCallback onToggleFavorit;
  final VoidCallback? onHapusSalah;

  const _KartuReview({
    required this.item,
    required this.onTekanSuara,
    required this.onToggleFavorit,
    this.onHapusSalah,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final kotoba = item.entry.kotoba;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _PillLabel(
                        teks: 'Bab ${item.entry.nomorBab}',
                        warnaLatar: colorScheme.surfaceContainerHighest,
                        warnaTeks: colorScheme.onSurfaceVariant,
                      ),
                      if (item.jumlahSalah > 0)
                        _PillLabel(
                          teks: 'Salah ${item.jumlahSalah}×',
                          warnaLatar: colorScheme.errorContainer,
                          warnaTeks: colorScheme.onErrorContainer,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  FuriganaText(
                    kana: kotoba.kana,
                    kanji: kotoba.kanji,
                    alignment: CrossAxisAlignment.start,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kotoba.romaji,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(kotoba.displayArti, style: textTheme.bodyLarge),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: onTekanSuara,
                  tooltip: 'Dengarkan pengucapan',
                  icon: const Icon(Icons.volume_up_outlined),
                ),
                IconButton(
                  onPressed: onToggleFavorit,
                  tooltip: item.isFavorit
                      ? 'Hapus dari favorit'
                      : 'Tambah ke favorit',
                  icon: Icon(
                    item.isFavorit ? Icons.star : Icons.star_border,
                    color: item.isFavorit
                        ? context.kotobaColors.star
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                if (onHapusSalah != null)
                  IconButton(
                    onPressed: onHapusSalah,
                    tooltip: 'Hapus dari daftar salah',
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PillLabel extends StatelessWidget {
  final String teks;
  final Color warnaLatar;
  final Color warnaTeks;

  const _PillLabel({
    required this.teks,
    required this.warnaLatar,
    required this.warnaTeks,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        teks,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: warnaTeks),
      ),
    );
  }
}

class _BannerOrphan extends StatelessWidget {
  final String pesan;

  const _BannerOrphan({required this.pesan});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Card(
        color: colorScheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Text(
            pesan,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colorScheme.onSecondaryContainer),
          ),
        ),
      ),
    );
  }
}

class _TampilanKosongReview extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;

  const _TampilanKosongReview({
    required this.ikon,
    required this.judul,
    required this.pesan,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 52, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 14),
            Text(
              judul,
              style: textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              pesan,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
