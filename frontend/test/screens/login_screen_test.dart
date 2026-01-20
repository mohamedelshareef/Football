import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockAuthBloc mockAuthBloc;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([AuthInitial()]));
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockAuthBloc,
        child: const LoginScreen(),
      ),
    );
  }

  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(createWidgetUnderTest());

    expect(
      find.textContaining('Enter the', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('Arena', findRichText: true), findsOneWidget);
    expect(find.text('INTERNACIONAL MOBILE NUMBER'), findsOneWidget);
    expect(find.text('SEND OTP'), findsOneWidget);
  });

  testWidgets('Entering phone and tapping Send OTP triggers event', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(createWidgetUnderTest());

    await tester.enterText(find.byType(TextFormField), '12345678');
    await tester.tap(find.text('SEND OTP'));
    await tester.pump();

    verify(() => mockAuthBloc.add(any())).called(1);
  });
}
