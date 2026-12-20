import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'kotoba_colors.dart';

class WashiArt extends StatelessWidget {
  final bool koi;

  const WashiArt.mountain({super.key}) : koi = false;
  const WashiArt.koi({super.key}) : koi = true;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 200 / 172,
      child: CustomPaint(
        painter: _InkPainting(koi, colors, context.kotobaColors.accent),
      ),
    );
  }
}

class _InkPainting extends CustomPainter {
  final bool koi;
  final ColorScheme colors;
  final Color sun;
  const _InkPainting(this.koi, this.colors, this.sun);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 200, size.height / 172);
    final ink = Paint()..color = colors.onSurface;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2
      ..color = colors.onSurface;
    final paper = Paint()..color = colors.surface;
    if (koi) {
      canvas.translate(0, 24);
      canvas.drawPath(
        Path()
          ..moveTo(15, 80)
          ..quadraticBezierTo(58, 23, 135, 55)
          ..quadraticBezierTo(158, 28, 190, 36)
          ..quadraticBezierTo(168, 63, 193, 82)
          ..quadraticBezierTo(158, 91, 136, 73)
          ..quadraticBezierTo(76, 114, 15, 80),
        Paint()..color = colors.secondaryContainer,
      );
      canvas.drawCircle(const Offset(45, 72), 4, ink);
      canvas.drawPath(
        Path()
          ..moveTo(66, 61)
          ..quadraticBezierTo(92, 47, 118, 60)
          ..moveTo(70, 73)
          ..quadraticBezierTo(98, 86, 119, 69)
          ..moveTo(19, 104)
          ..quadraticBezierTo(50, 121, 77, 108)
          ..moveTo(96, 108)
          ..quadraticBezierTo(128, 119, 157, 99),
        line,
      );
      return;
    }
    canvas.drawCircle(const Offset(135, 65), 49, Paint()..color = sun);
    canvas.drawPath(
      Path()
        ..moveTo(4, 136)
        ..lineTo(85, 50)
        ..lineTo(109, 77)
        ..lineTo(126, 61)
        ..lineTo(198, 136)
        ..close(),
      ink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(64, 73)
        ..lineTo(85, 50)
        ..lineTo(103, 71)
        ..lineTo(92, 67)
        ..lineTo(84, 75)
        ..lineTo(76, 68)
        ..close(),
      paper,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 7)
        ..quadraticBezierTo(38, 32, 82, 9)
        ..moveTo(23, 17)
        ..lineTo(49, 42),
      line,
    );
    for (final center in const [
      Offset(74, 12),
      Offset(46, 39),
      Offset(31, 18),
    ]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      for (var i = 0; i < 5; i++) {
        canvas.rotate(2 * math.pi / 5);
        canvas.drawOval(
          const Rect.fromLTWH(-4, -11, 8, 12),
          Paint()..color = colors.primaryContainer,
        );
      }
      canvas.drawCircle(Offset.zero, 2, ink);
      canvas.restore();
    }
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(70, 119);
      canvas.scale(side, 1);
      final page = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(27, -14, 56, -3)
        ..lineTo(56, 33)
        ..quadraticBezierTo(27, 22, 0, 36)
        ..close();
      canvas.drawPath(page, paper);
      canvas.drawPath(page, line);
      for (final y in [10.0, 18.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(8, y)
            ..quadraticBezierTo(26, y - 8, 46, y - 3),
          line..color = sun,
        );
      }
      line.color = colors.onSurface;
      canvas.restore();
    }
    canvas.drawOval(const Rect.fromLTWH(136, 120, 54, 39), ink);
    canvas.drawOval(const Rect.fromLTWH(135, 119, 56, 12), paper);
    canvas.drawOval(
      const Rect.fromLTWH(139, 123, 48, 7),
      Paint()..color = colors.tertiary,
    );
    canvas.drawLine(const Offset(133, 158), const Offset(194, 158), line);
    canvas.drawPath(
      Path()
        ..moveTo(157, 114)
        ..cubicTo(146, 104, 169, 99, 156, 90),
      line..color = colors.surface,
    );
  }

  @override
  bool shouldRepaint(_InkPainting old) =>
      old.koi != koi || old.colors != colors || old.sun != sun;
}
