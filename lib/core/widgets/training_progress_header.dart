import 'package:material_ui/material_ui.dart';

import 'app_badge.dart';

class TrainingProgressHeader extends StatelessWidget {
  final int currentIndex;
  final int totalCount;
  final String sessionTitle;
  final String? aspectLabel;

  const TrainingProgressHeader({
    super.key,
    required this.currentIndex,
    required this.totalCount,
    required this.sessionTitle,
    this.aspectLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = totalCount == 0 ? 0.0 : (currentIndex + 1) / totalCount;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  sessionTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (aspectLabel != null) ...[
                const SizedBox(width: 8),
                AppBadge(
                  label: aspectLabel!,
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                ),
              ],
              const SizedBox(width: 8),
              AppBadge(
                label: '${currentIndex + 1} /$totalCount',
                backgroundColor: colorScheme.surfaceContainer,
                foregroundColor: colorScheme.onSurface,
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: colorScheme.surfaceContainerHigh,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}