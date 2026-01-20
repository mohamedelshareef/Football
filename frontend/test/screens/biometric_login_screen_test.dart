import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/auth/presentation/screens/biometric_login_screen.dart';
import 'package:frontend/core/services/biometric_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';

class MockBiometricService extends Mock implements BiometricService {}

class MockAuthBloc extends Mock implements AuthBloc {}

void main() {
  late MockBiometricService mockBioService;
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockBioService = MockBiometricService();
    mockAuthBloc = MockAuthBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: BiometricLoginScreen(biometricService: mockBioService),
      ),
    );
  }

  testWidgets('render biometric login', (WidgetTester tester) async {
    when(() => mockBioService.authenticate()).thenAnswer((_) async => false);

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pumpAndSettle();

    expect(find.byType(ElevatedButton), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
