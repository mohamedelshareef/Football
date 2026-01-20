import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/profile/presentation/screens/profile_screen.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/data/models/user.dart';
import '../helpers/mock_go_router.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockGoRouter mockGoRouter;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockGoRouter = MockGoRouter();
    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([AuthInitial()]));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: BlocProvider<AuthBloc>.value(
          value: mockAuthBloc,
          child: const ProfileScreen(),
        ),
      ),
    );
  }

  testWidgets('ProfileScreen renders user info', (WidgetTester tester) async {
    final user = User(
      id: '1',
      phone: '123',
      displayName: 'TestUser',
      role: 'user',
    );
    when(() => mockAuthBloc.state).thenReturn(AuthAuthenticated(user));

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('TestUser'), findsOneWidget);
    expect(find.text('Profile Hub'), findsOneWidget);
    expect(find.text('Total Points'), findsOneWidget);
  });

  testWidgets('Logout calls bloc event', (WidgetTester tester) async {
    final user = User(id: '1', phone: '123', role: 'user');
    when(() => mockAuthBloc.state).thenReturn(AuthAuthenticated(user));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.scrollUntilVisible(find.text('LOGOUT SESSION'), 500);
    await tester.tap(find.text('LOGOUT SESSION'));

    verify(() => mockAuthBloc.add(any(that: isA<AuthLogout>()))).called(1);
  });
}
