import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kotobatrainer/core/sound/sound_service.dart';
import 'package:kotobatrainer/core/theme/app_theme.dart';
import 'package:kotobatrainer/core/tts/tts_service.dart';
import 'package:kotobatrainer/data/database/app_database.dart';
import 'package:kotobatrainer/data/models/bab.dart';
import 'package:kotobatrainer/data/models/kotoba.dart';
import 'package:kotobatrainer/data/repositories/progress_repository.dart';
import 'package:kotobatrainer/features/chapter/chapter_screen.dart';
import 'package:kotobatrainer/features/settings/settings_controller.dart';
import 'package:kotobatrainer/main.dart';

void main() {
  testWidgets('Menampilkan judul Kotoba Trainer saat dibuka', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      KotobaTrainerApp(database: AppDatabase.memory()),
    );

    expect(find.text('Kotoba Trainer'), findsOneWidget);
  });

  for (final width in [320.0, 412.0, 800.0]) {
    testWidgets('Bab, flashcard dan ulangi salah pada lebar $width', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 700);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsController();
      await settings.setAutoPlayOnQuestion(false);
      final bab = Bab(
        nomor: 1,
        judul: 'Kata kerja',
        sumber: SumberBab.importLokal,
        kotoba: [
          Kotoba(kana: 'たべる', kanji: '食べる', romaji: 'taberu', arti: ['makan']),
        ],
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProgressRepository()),
            ChangeNotifierProvider(create: (_) => settings),
            ChangeNotifierProvider(create: (_) => TtsService()),
            Provider(
              create: (_) => SoundService(),
              dispose: (_, s) => s.dispose(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: ChapterScreen(bab: bab),
          ),
        ),
      );

      Future<void> tap(String label) async {
        final item = find.text(label);
        await tester.ensureVisible(item);
        await tester.pumpAndSettle();
        await tester.tap(item);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      await tester.tap(find.byTooltip('Tukar soal dan jawaban'));
      await tester.pumpAndSettle();
      expect(find.text('Arti → Kana'), findsOneWidget);
      await tester.tap(find.byTooltip('Tukar soal dan jawaban'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Flashcard'), 180);
      await tap('Flashcard');
      expect(find.text('Hafal'), findsNothing);
      await tap('Lihat Romaji');
      expect(find.text('taberu'), findsOneWidget);
      expect(find.text('Belum'), findsNothing);
      await tap('Lihat Arti');
      expect(find.text('makan'), findsOneWidget);
      await tap('Belum');
      expect(find.text('0%'), findsOneWidget);
      await tap('Ulangi yang Salah (1)');
      expect(find.text('Lihat Romaji'), findsOneWidget);
    });
  }
}
