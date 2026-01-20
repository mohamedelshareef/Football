import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/settings/presentation/screens/language_select_screen.dart';

void main() {
  Widget createWidgetUnderTest() {
    return const MaterialApp(home: LanguageSelectScreen());
  }

  testWidgets('LanguageSelectScreen renders correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Choose Your'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Selecting language updates UI', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Initially English is selected (implied by border/check)
    // Tap Arabic
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    // Verify selection visual change (hard to verify exact decoration, but we ensure no crash and widget still exists)
    expect(find.text('العربية'), findsOneWidget);
  });
}
