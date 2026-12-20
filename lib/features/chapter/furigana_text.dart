import 'package:material_ui/material_ui.dart';

class FuriganaText extends StatelessWidget {
  final String kana;
  final String? kanji;
  final TextStyle? mainStyle;
  final TextStyle? furiganaStyle;
  final CrossAxisAlignment alignment;

  const FuriganaText({
    super.key,
    required this.kana,
    this.kanji,
    this.mainStyle,
    this.furiganaStyle,
    this.alignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final textAlign = alignment == CrossAxisAlignment.center
        ? TextAlign.center
        : TextAlign.start;

    final gayaUtama = (mainStyle ?? textTheme.headlineSmall)?.copyWith(
      height: 1.2,
    );
    final kanjiBersih = kanji?.trim();

    if (kanjiBersih == null || kanjiBersih.isEmpty) {
      return Text(kana, textAlign: textAlign, style: gayaUtama);
    }

    final gayaFurigana =
        (furiganaStyle ??
                textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ))
            ?.copyWith(height: 1.15);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        Text(kana, textAlign: textAlign, style: gayaFurigana),
        const SizedBox(height: 2),
        Text(kanjiBersih, textAlign: textAlign, style: gayaUtama),
      ],
    );
  }
}
