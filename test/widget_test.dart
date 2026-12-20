import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jugnu/features/authentication/screens/splash_screen.dart';
import 'package:jugnu/features/home/screens/home_screen.dart';
import 'package:jugnu/main.dart';

void main() {
  test('MusicCoApp widget can be constructed', () {
    const app = MusicCoApp();
    expect(app, isNotNull);
  });

  testWidgets('Splash screen shows Music Co branding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Music Co'), findsWidgets);
    expect(find.text('Listen together'), findsOneWidget);
  });

  testWidgets('Home avatar uses first-name initial with A fallback', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(firstName: 'Zara')),
    );
    expect(find.text('Z'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    expect(find.text('A'), findsOneWidget);
  });
}
