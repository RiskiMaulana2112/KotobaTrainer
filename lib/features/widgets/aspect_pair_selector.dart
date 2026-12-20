import 'package:material_ui/material_ui.dart';

import '../../core/theme/kotoba_colors.dart';
import '../../core/utils/kotoba_enums.dart';
import '../../core/widgets/app_badge.dart';
import '../../data/models/kotoba.dart';
import '../chapter/furigana_text.dart';

class AspectPairSelector extends StatelessWidget {
  final AspekKotoba aspekSoal;
  final AspekKotoba aspekJawaban;
  final ValueChanged<AspekKotoba> onPilihSoal;
  final ValueChanged<AspekKotoba> onPilihJawaban;
  final VoidCallback? onTukar;
  final Kotoba? previewKotoba;

  const AspectPairSelector({
    super.key,
    required this.aspekSoal,
    required this.aspekJawaban,
    required this.onPilihSoal,
    required this.onPilihJawaban,
    this.onTukar,
    this.previewKotoba,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kotobaColors = context.kotobaColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Arah latihan',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (onTukar != null)
                  TextButton.icon(
                    onPressed: onTukar,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                    label: const Text('Tukar'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Soal',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final aspek in AspekKotoba.values)
                  ChoiceChip(
                    label: Text(aspek.label),
                    selected: aspekSoal == aspek,
                    showCheckmark: false,
                    onSelected: (_) => onPilihSoal(aspek),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Jawaban',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final aspek in AspekKotoba.values)
                  ChoiceChip(
                    label: Text(aspek.label),
                    selected: aspekJawaban == aspek,
                    showCheckmark: false,
                    onSelected: (_) => onPilihJawaban(aspek),
                  ),
              ],
            ),
            if (previewKotoba != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kotobaColors.cardBorder),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Row(
                    key: ValueKey('${aspekSoal.name}_${aspekJawaban.name}'),
                    children: [
                      Expanded(
                        child: _PreviewBox(
                          label: 'Contoh soal',
                          kotoba: previewKotoba!,
                          aspek: aspekSoal,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: colorScheme.primary,
                        ),
                      ),
                      Expanded(
                        child: _PreviewBox(
                          label: 'Jawaban',
                          kotoba: previewKotoba!,
                          aspek: aspekJawaban,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewBox extends StatelessWidget {
  final String label;
  final Kotoba kotoba;
  final AspekKotoba aspek;

  const _PreviewBox({
    required this.label,
    required this.kotoba,
    required this.aspek,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final Widget isi;
    switch (aspek) {
      case AspekKotoba.kana:
        isi = FuriganaText(
          kana: kotoba.kana,
          kanji: kotoba.kanji,
          mainStyle: theme.textTheme.titleMedium,
          furiganaStyle: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        );
      case AspekKotoba.romaji:
        isi = Text(
          kotoba.romaji,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colorScheme.primary,
          ),
        );
      case AspekKotoba.arti:
        isi = Text(
          kotoba.displayArti,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppBadge(label: label),
        const SizedBox(height: 8),
        isi,
      ],
    );
  }
}