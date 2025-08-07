import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smoking_cessation_app/main.dart';

void main() {
  group('App Widget Tests', () {
    testWidgets('App should start with splash screen', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(
        const ProviderScope(
          child: SmokingCessationApp(),
        ),
      );

      // Verify that splash screen is shown
      expect(find.text('QuitSmart AI'), findsOneWidget);
      expect(find.text('Your AI-Powered Journey to Freedom'), findsOneWidget);
    });

    testWidgets('Splash screen should show loading indicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: SmokingCessationApp(),
        ),
      );

      // Verify loading indicator is present
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Preparing your personalized experience...'), findsOneWidget);
    });
  });

  group('Theme Tests', () {
    testWidgets('App should use Material Design 3', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: SmokingCessationApp(),
        ),
      );

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.theme?.useMaterial3, isTrue);
    });

    testWidgets('App should support dark theme', (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: SmokingCessationApp(),
        ),
      );

      final MaterialApp app = tester.widget(find.byType(MaterialApp));
      expect(app.darkTheme, isNotNull);
      expect(app.themeMode, ThemeMode.system);
    });
  });
}
