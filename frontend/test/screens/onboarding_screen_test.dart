import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  Widget createWidgetUnderTest() {
    return const MaterialApp(home: OnboardingScreen());
  }

  testWidgets('OnboardingScreen renders initial page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.textContaining('Gather', findRichText: true), findsOneWidget);
    expect(find.textContaining('Team', findRichText: true), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('Navigation through pages works', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Page 1 -> Next
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Predict', findRichText: true), findsOneWidget);
    expect(find.textContaining('Win', findRichText: true), findsOneWidget);

    // Page 2 -> Next
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Climb', findRichText: true), findsOneWidget);
    expect(find.textContaining('Ranks', findRichText: true), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
