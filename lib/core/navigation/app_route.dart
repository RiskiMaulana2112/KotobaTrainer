import 'package:material_ui/material_ui.dart';

class AppRoute {
  const AppRoute._();

  static final Animatable<Offset> _tweenMasuk = Tween<Offset>(
    begin: const Offset(0.08, 0.0),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static final Animatable<Offset> _tweenKeluar = Tween<Offset>(
    begin: Offset.zero,
    end: const Offset(-0.04, 0.0),
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static final Animatable<double> _tweenOpacity = Tween<double>(
    begin: 0.0,
    end: 1.0,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  /// Transisi slide horizontal + fade ringan untuk perpindahan antar layar.
  static Route<T> ke<T>(Widget halaman) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 190),
      pageBuilder: (context, animation, secondaryAnimation) => halaman,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        return SlideTransition(
          position: secondaryAnimation.drive(_tweenKeluar),
          child: SlideTransition(
            position: animation.drive(_tweenMasuk),
            child: FadeTransition(
              opacity: animation.drive(_tweenOpacity),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
