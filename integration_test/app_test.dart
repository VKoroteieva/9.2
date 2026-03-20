import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_application_1/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Integration: Add Note Flow', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Перевірка початкового стану
    expect(find.text('Empty State'), findsOneWidget);

    // Додавання
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.byKey(const Key('title_field')), 'My Final Note');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // Перевірка результату
    expect(find.text('My Final Note'), findsOneWidget);
  });
}
