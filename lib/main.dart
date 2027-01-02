import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/sound/sound_service.dart';
import 'core/theme/app_theme.dart';
import 'core/tts/tts_service.dart';
import 'data/database/app_database.dart';
import 'data/repositories/bab_repository.dart';
import 'data/repositories/item_progress_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'features/home/home_screen.dart';
import 'features/settings/settings_controller.dart';

void main() {
  runApp(const KotobaTrainerApp());
}

class KotobaTrainerApp extends StatelessWidget {
  /// Opsional: injeksi database untuk pengujian (default: file SQLite).
  final AppDatabase? database;

  const KotobaTrainerApp({super.key, this.database});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AppDatabase>(
          create: (_) => database ?? AppDatabase(),
          dispose: (_, db) => db.close(),
        ),
        ChangeNotifierProvider<ItemProgressRepository>(
          lazy: false,
          create: (context) => ItemProgressRepository(
            db: context.read<AppDatabase>(),
          )..initialize(),
        ),
        ChangeNotifierProvider<BabRepository>(
          create: (_) => BabRepository()..muatSemuaBab(),
        ),
        ChangeNotifierProvider<ProgressRepository>(
          create: (_) => ProgressRepository()..muatProgres(),
        ),
        ChangeNotifierProvider<SettingsController>(
          create: (_) => SettingsController()..muatPengaturan(),
        ),
        ChangeNotifierProvider<TtsService>(create: (_) => TtsService()),
        Provider<SoundService>(
          create: (_) => SoundService(),
          dispose: (_, service) => service.dispose(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConstants.appName,
        theme: AppTheme.light(),
        home: const HomeScreen(),
      ),
    );
  }
}
