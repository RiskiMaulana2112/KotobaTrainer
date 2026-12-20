import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/kotoba_colors.dart';
import '../../core/tts/tts_service.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/progress_repository.dart';
import '../chapter/furigana_text.dart';
import '../settings/settings_controller.dart';
import 'session_result.dart';

class SessionResultScreen extends StatefulWidget {
  final SessionResult hasil;
  final void Function(BuildContext context, List<KotobaEntry> daftarSalah)?
  onUlangiSalah;
  final void Function(BuildContext context)? onUlangiSemua;

  const SessionResultScreen({
    super.key,
    required this.hasil,
    this.onUlangiSalah,
    this.onUlangiSemua,
  });

  @override
  State<SessionResultScreen> createState() => _SessionResultScreenState();
}

class _SessionResultScreenState extends State<SessionResultScreen> {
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
    final progress = context.watch<ProgressRepository>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasil = widget.hasil;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Sesi'),
        backgroundColor: colorScheme.secondary,
        foregroundColor: colorScheme.surface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.surface,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            decoration: BoxDecoration(
              color: colorScheme.secondary,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasil.judulSesi,
                    style: textTheme.headlineMedium?.copyWith(
                      color: colorScheme.surface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${hasil.mode.label} • ${hasil.aspekSoal.label} → '
                    '${hasil.aspekJawaban.label}',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.surface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${hasil.jumlahBenar} dari ${hasil.totalSoal} kotoba dijawab benar.',
                    style: textTheme.bodyLarge?.copyWith(
                      color: colorScheme.surface,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _KotakStatistik(
                        label: 'Akurasi',
                        nilai: '${hasil.persentaseBenar}%',
                        warnaLatar: colorScheme.surface,
                        warnaTeks: colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      _KotakStatistik(
                        label: 'Benar',
                        nilai: '${hasil.jumlahBenar}',
                        warnaLatar: colorScheme.secondaryContainer,
                        warnaTeks: colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 8),
                      _KotakStatistik(
                        label: 'Salah',
                        nilai: '${hasil.jumlahSalah}',
                        warnaLatar: hasil.jumlahSalah > 0
                            ? colorScheme.errorContainer
                            : colorScheme.surfaceContainerHighest,
                        warnaTeks: hasil.jumlahSalah > 0
                            ? colorScheme.onErrorContainer
                            : colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (hasil.daftarSalah.isEmpty)
            Card(
              color: colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Semua ${hasil.totalSoal} kotoba dijawab benar. '
                        'Tidak ada daftar yang perlu diulang.',
                        style: TextStyle(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Text(
              'Kotoba yang Salah (${hasil.daftarSalah.length})',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final entry in hasil.daftarSalah)
              _KartuKotobaSalah(
                entry: entry,
                isFavorit: progress.isFavorit(entry.progressKey),
                onTekanSuara: () => _putarSuara(entry.kotoba.kana),
                onToggleFavorit: () =>
                    progress.toggleFavorit(entry.progressKey),
              ),
          ],
          const SizedBox(height: 20),
          if (hasil.daftarSalah.isNotEmpty && widget.onUlangiSalah != null) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => widget.onUlangiSalah!(
                  context,
                  List<KotobaEntry>.from(hasil.daftarSalah),
                ),
                icon: const Icon(Icons.refresh),
                label: Text('Ulangi yang Salah (${hasil.daftarSalah.length})'),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (widget.onUlangiSemua != null && hasil.totalSoal > 0) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => widget.onUlangiSemua!(context),
                icon: const Icon(Icons.replay),
                label: Text('Ulangi Semua (${hasil.totalSoal})'),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextButton.icon(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Beranda'),
                ),
              ),
            ],
          ),
        ],
      ),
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

class _KotakStatistik extends StatelessWidget {
  final String label;
  final String nilai;
  final Color warnaLatar;
  final Color warnaTeks;

  const _KotakStatistik({
    required this.label,
    required this.nilai,
    required this.warnaLatar,
    required this.warnaTeks,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: warnaLatar,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                nilai,
                style: textTheme.headlineSmall?.copyWith(
                  color: warnaTeks,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: textTheme.labelMedium?.copyWith(color: warnaTeks),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KartuKotobaSalah extends StatelessWidget {
  final KotobaEntry entry;
  final bool isFavorit;
  final VoidCallback onTekanSuara;
  final VoidCallback onToggleFavorit;

  const _KartuKotobaSalah({
    required this.entry,
    required this.isFavorit,
    required this.onTekanSuara,
    required this.onToggleFavorit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final kotoba = entry.kotoba;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  tooltip: isFavorit
                      ? 'Hapus dari favorit'
                      : 'Tambah ke favorit',
                  icon: Icon(
                    isFavorit ? Icons.star : Icons.star_border,
                    color: isFavorit
                        ? context.kotobaColors.star
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
