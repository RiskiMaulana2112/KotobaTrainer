import 'package:material_ui/material_ui.dart';

Future<bool> showExitConfirmDialog(
  BuildContext context, {
  String title = 'Keluar dari sesi latihan?',
  String message =
      'Progres sesi yang sedang berjalan akan ditutup. Catatan salah yang '
      'sudah terjadi tetap tersimpan.',
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colorScheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: Icon(Icons.logout_rounded, color: colorScheme.secondary),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Lanjut Belajar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      );
    },
  );
  return hasil ?? false;
}

class TrainingExitGuard extends StatelessWidget {
  final bool enabled;
  final VoidCallback? onExitConfirmed;
  final Widget child;

  const TrainingExitGuard({
    super.key,
    required this.enabled,
    this.onExitConfirmed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: !enabled,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || !enabled) return;
        final keluar = await showExitConfirmDialog(context);
        if (!keluar || !context.mounted) return;
        onExitConfirmed?.call();
        Navigator.of(context).pop();
      },
      child: child,
    );
  }
}
