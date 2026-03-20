import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  Widget createWidget(Widget child) => ChangeNotifierProvider(
        create: (_) => NoteProvider(),
        child: MaterialApp(home: child),
      );

  group('Widget Tests (10 cases)', () {
    testWidgets('1-5. NoteFormScreen Validation and UI', (tester) async {
      await tester.pumpWidget(createWidget(const NoteFormScreen()));

      expect(find.byKey(const Key('title_field')),
          findsOneWidget); // Finder byKey [cite: 171]
      expect(find.text('Save'), findsOneWidget); // Finder byText [cite: 171]
      expect(find.byType(ElevatedButton),
          findsOneWidget); // Finder byType [cite: 171]

      await tester.tap(find.text('Save'));
      await tester.pump();
      expect(find.text('Error: Empty'),
          findsOneWidget); // Matcher findsOneWidget [cite: 174]
      expect(find.byIcon(Icons.add),
          findsNothing); // Matcher findsNothing [cite: 174]
    });

    testWidgets('6-10. NoteListScreen UI', (tester) async {
      await tester.pumpWidget(createWidget(const NoteListScreen()));

      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Empty State'), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(
          find.byIcon(Icons.add), findsOneWidget); // Finder byIcon [cite: 171]
      expect(find.text('Non-existent Note'), findsNothing);
    });
  });
}
