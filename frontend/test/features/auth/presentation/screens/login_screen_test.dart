import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:frontend/l10n/app_localizations.dart';

// Mocks
class MockGoRouter extends Mock implements GoRouter {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockGoRouter mockRouter;
  late MockAuthBloc mockAuthBloc;

  setUp(() {
    mockRouter = MockGoRouter();
    mockAuthBloc = MockAuthBloc();
    registerFallbackValue('');
    when(
      () => mockRouter.push(any(), extra: any(named: 'extra')),
    ).thenAnswer((_) => Future.value(null));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: InheritedGoRouter(
        goRouter: mockRouter,
        child: BlocProvider<AuthBloc>(
          create: (_) => mockAuthBloc,
          child: LoginScreen(),
        ),
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }

  testWidgets('renders login screen elements', (tester) async {
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());

    await tester.pumpWidget(createWidgetUnderTest());

    expect(
      find.text('Enter the \nArena'),
      findsOneWidget,
    ); // RichText might be split
    // Or just find 'Arena'
    expect(find.text('Arena'), findsOneWidget);
    expect(find.text('INTERNACIONAL MOBILE NUMBER'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('SEND OTP'), findsOneWidget);
  });

  testWidgets('submits phone number when SEND OTP is tapped', (tester) async {
    when(() => mockAuthBloc.state).thenReturn(AuthInitial());

    await tester.pumpWidget(createWidgetUnderTest());

    await tester.enterText(find.byType(TextFormField), '12345678');
    await tester.tap(find.text('SEND OTP'));
    await tester.pump();

    verify(() => mockAuthBloc.add(AuthOtpRequested('12345678'))).called(1);
  });

  testWidgets('shows loading indicator when AuthLoading', (tester) async {
    when(() => mockAuthBloc.state).thenReturn(AuthLoading());

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('SEND OTP'), findsNothing);
  });

  testWidgets('navigates to /verify on AuthOtpSent', (tester) async {
    whenListen(
      mockAuthBloc,
      Stream.fromIterable([AuthInitial(), AuthOtpSent('12345678')]),
      initialState: AuthInitial(),
    );

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(); // Trigger listener

    verify(() => mockRouter.push('/verify', extra: '12345678')).called(1);
  });

  testWidgets('shows snackbar on AuthError', (tester) async {
    whenListen(
      mockAuthBloc,
      Stream.fromIterable([AuthInitial(), AuthError('Invalid Phone')]),
      initialState: AuthInitial(),
    );

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(); // Trigger listener
    await tester.pumpAndSettle(); // SnackBar animation

    expect(find.text('Invalid Phone'), findsOneWidget);
  });
}
