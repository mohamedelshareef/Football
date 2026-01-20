import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/data/repositories/auth_repository.dart';
import 'package:frontend/features/auth/data/models/user.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

class MockAuthRepository extends Mock implements AuthRepository {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockAuthRepository mockAuthRepository;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockAuthRepository = MockAuthRepository();
    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([AuthInitial()]));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>.value(value: mockAuthRepository),
        ],
        child: BlocProvider<AuthBloc>.value(
          value: mockAuthBloc,
          child: const EditProfileScreen(),
        ),
      ),
    );
  }

  testWidgets('EditProfileScreen pre-fills name', (WidgetTester tester) async {
    final user = User(
      id: '1',
      phone: '123',
      displayName: 'ExistingName',
      role: 'user',
    );
    when(() => mockAuthBloc.state).thenReturn(AuthAuthenticated(user));

    await tester.pumpWidget(createWidgetUnderTest());

    expect(find.text('ExistingName'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
  });
}
