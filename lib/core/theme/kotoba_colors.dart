import 'package:material_ui/material_ui.dart';

@immutable
class KotobaColors extends ThemeExtension<KotobaColors> {
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color star;
  final Color accent;
  final Color typingAccent;
  final Color headerStart;
  final Color headerEnd;
  final Color cardBorder;

  const KotobaColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.star,
    required this.accent,
    required this.typingAccent,
    required this.headerStart,
    required this.headerEnd,
    required this.cardBorder,
  });

  static const KotobaColors light = KotobaColors(
    success: Color(0xFF287A4E),
    successContainer: Color(0xFFDDF2E5),
    onSuccessContainer: Color(0xFF134429),
    warning: Color(0xFFB56A0D),
    warningContainer: Color(0xFFFDEED4),
    onWarningContainer: Color(0xFF5D3404),
    star: Color(0xFFA34F27),
    accent: Color(0xFFBF6538),
    typingAccent: Color(0xFF58683C),
    headerStart: Color(0xFF2E3A28),
    headerEnd: Color(0xFF211C17),
    cardBorder: Color(0xFFDCCDB6),
  );

  static const KotobaColors dark = KotobaColors(
    success: Color(0xFF7AD6A0),
    successContainer: Color(0xFF1B3B28),
    onSuccessContainer: Color(0xFFD2F3DF),
    warning: Color(0xFFF3B761),
    warningContainer: Color(0xFF3E2B10),
    onWarningContainer: Color(0xFFFBE3BE),
    star: Color(0xFFF9C144),
    accent: Color(0xFFE88D60),
    typingAccent: Color(0xFF8EA9E8),
    headerStart: Color(0xFF21524A),
    headerEnd: Color(0xFF163530),
    cardBorder: Color(0xFF2E3532),
  );

  @override
  KotobaColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? star,
    Color? accent,
    Color? typingAccent,
    Color? headerStart,
    Color? headerEnd,
    Color? cardBorder,
  }) {
    return KotobaColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      star: star ?? this.star,
      accent: accent ?? this.accent,
      typingAccent: typingAccent ?? this.typingAccent,
      headerStart: headerStart ?? this.headerStart,
      headerEnd: headerEnd ?? this.headerEnd,
      cardBorder: cardBorder ?? this.cardBorder,
    );
  }

  @override
  KotobaColors lerp(covariant ThemeExtension<KotobaColors>? other, double t) {
    if (other is! KotobaColors) return this;
    return KotobaColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      star: Color.lerp(star, other.star, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      typingAccent: Color.lerp(typingAccent, other.typingAccent, t)!,
      headerStart: Color.lerp(headerStart, other.headerStart, t)!,
      headerEnd: Color.lerp(headerEnd, other.headerEnd, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
    );
  }
}

extension KotobaColorsContext on BuildContext {
  KotobaColors get kotobaColors {
    final theme = Theme.of(this);
    return theme.extension<KotobaColors>() ??
        (theme.brightness == Brightness.dark
            ? KotobaColors.dark
            : KotobaColors.light);
  }
}
