<<<<<<< HEAD
=======
import 'package:flutter/material.dart';
>>>>>>> origin/main
import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/main.dart';

void main() {
<<<<<<< HEAD
  test('MusicCoApp widget can be constructed', () {
    const app = MusicCoApp();
    expect(app, isNotNull);
=======
  testWidgets('Music Co opens in Light Mode', (WidgetTester tester) async {
    await tester.pumpWidget(const MusicCoApp());

    expect(find.text('Music Co'), findsWidgets);
    expect(find.text('Light Mode'), findsOneWidget);
  });

  testWidgets('User can switch between Light and Dark Mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MusicCoApp());

    // Check initial Light Mode.
    expect(find.text('Light Mode'), findsOneWidget);

    // Switch to Dark Mode.
    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pumpAndSettle();

    expect(find.text('Dark Mode'), findsOneWidget);

    // Switch back to Light Mode.
    await tester.tap(find.byIcon(Icons.light_mode));
    await tester.pumpAndSettle();

    expect(find.text('Light Mode'), findsOneWidget);
>>>>>>> origin/main
  });
}