import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/kotoba_colors.dart';
import '../../core/tts/tts_service.dart';
import '../../data/models/kotoba_entry.dart';
import '../../data/repositories/progress_repository.dart';
import '../settings/settings_controller.dart';
import 'furigana_text.dart';

class ReadScreen extends StatefulWidget {
  final String judul;
  final List<KotobaEntry> daftarItem;

  const ReadScreen({
    super.key,
    required this.judul,
    required this.daftarItem,
  });

  @override
  State<ReadScreen> createState() => _ReadScreenState();
}

class _ReadScreenState extends State<ReadScreen> {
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

    return Scaffold(
      appBar: AppBar(
        title: Text('Baca • ${widget.judul}'),
        backgroundColor: colorScheme.inversePrimary,
      ),
      body: widget.daftarItem.isEmpty
          ? const Center(
              child: Text('Tidak ada kotoba untuk ditampilkan.'),
            )
          : Column(
              children: [
                if (progress.pesanError != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Card(
                      color: colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          progress.pesanError!,
                          style: TextStyle(color: colorScheme.onErrorContainer),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.daftarItem.length,
                    itemBuilder: (context, index) {
                      final entry = widget.daftarItem[index];
                      final isFavorit = progress.isFavorit(entry.progressKey);

                      return _KartuKotobaBaca(
                        nomorUrut: index + 1,
                        entry: entry,
                        isFavorit: isFavorit,
                        onTekanSuara: () => _putarSuara(entry.kotoba.kana),
                        onToggleFavorit: () =>
                            progress.toggleFavorit(entry.progressKey),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _putarSuara(String kana) async {
    final settings = context.read<SettingsController>();
    // Selalu kirim kana (bukan kanji) agar pembacaan TTS sesuai JSON.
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

class _KartuKotobaBaca extends StatelessWidget {
  final int nomorUrut;
  final KotobaEntry entry;
  final bool isFavorit;
  final VoidCallback onTekanSuara;
  final VoidCallback onToggleFavorit;

  const _KartuKotobaBaca({
    required this.nomorUrut,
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$nomorUrut',
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FuriganaText(
                    kana: kotoba.kana,
                    kanji: kotoba.kanji,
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
                  Text(
                    kotoba.displayArti,
                    style: textTheme.bodyLarge,
                  ),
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