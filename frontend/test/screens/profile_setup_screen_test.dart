import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/profile/presentation/screens/profile_setup_screen.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: RepositoryProvider<AuthRepository>.value(
        value: mockAuthRepository,
        child: const ProfileSetupScreen(),
      ),
    );
  }

  testWidgets('ProfileSetupScreen renders correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('Build Your Legend'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
  });

  testWidgets('Selecting avatar works', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    // Tap first avatar
    // Finding by type GridView then first child? Or strictly text?
    // Avatars have names "STRIKER", "THE WALL" etc in uppercase.
    await tester.tap(find.text('STRIKER'));
    await tester.pump();

    // Verify selection (check icon visible)
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
