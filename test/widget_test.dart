import 'package:flutter_test/flutter_test.dart';

import 'package:kotobatrainer/main.dart';

void main() {
  testWidgets('Menampilkan judul Kotoba Trainer saat dibuka', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KotobaTrainerApp());

    expect(find.text('Kotoba Trainer'), findsOneWidget);
  });
}
