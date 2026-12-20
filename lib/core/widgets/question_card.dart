import 'package:material_ui/material_ui.dart';

import '../theme/kotoba_colors.dart';
import 'app_badge.dart';

class QuestionCard extends StatelessWidget {
  final String labelAspek;
  final Widget konten;
  final VoidCallback? onTekanSuara;
  final bool disableAudio;
  final bool isFavorit;
  final VoidCallback? onToggleFavorit;

  const QuestionCard({
    super.key,
    required this.labelAspek,
    required this.konten,
    this.onTekanSuara,
    this.disableAudio = false,
    this.isFavorit = false,
    this.onToggleFavorit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kotobaColors = context.kotobaColors;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? colorScheme.surfaceContainerLow
            : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kotobaColors.cardBorder),
        boxShadow: theme.brightness == Brightness.dark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: AppBadge(
                      label: labelAspek,
                      backgroundColor: colorScheme.surfaceContainer,
                      foregroundColor: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (onToggleFavorit != null)
                  IconButton(
                    onPressed: onToggleFavorit,
                    tooltip: isFavorit
                        ? 'Hapus dari favorit'
                        : 'Tambah ke favorit',
                    icon: Icon(
                      isFavorit
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: isFavorit
                          ? kotobaColors.star
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            konten,
            if (onTekanSuara != null) ...[
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: disableAudio ? null : onTekanSuara,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(148, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('Dengarkan'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}