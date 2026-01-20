import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/leaderboard/presentation/screens/global_leaderboard_screen.dart';
import 'package:frontend/features/leaderboard/presentation/bloc/leaderboard_bloc.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/auth/data/models/user.dart';
import '../helpers/mock_go_router.dart';

class MockLeaderboardBloc extends Mock implements LeaderboardBloc {}

class MockAuthBloc extends Mock implements AuthBloc {}

class FakeLeaderboardEvent extends Fake implements LeaderboardEvent {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockLeaderboardBloc mockLeaderboardBloc;
  late MockAuthBloc mockAuthBloc;
  late MockGoRouter mockGoRouter;

  setUpAll(() {
    registerFallbackValue(FakeLeaderboardEvent());
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockLeaderboardBloc = MockLeaderboardBloc();
    mockAuthBloc = MockAuthBloc();
    mockGoRouter = MockGoRouter();

    when(
      () => mockLeaderboardBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([LeaderboardLoading()]));
    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([AuthInitial()]));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<LeaderboardBloc>.value(value: mockLeaderboardBloc),
            BlocProvider<AuthBloc>.value(value: mockAuthBloc),
          ],
          child: const GlobalLeaderboardScreen(),
        ),
      ),
    );
  }

  testWidgets('GlobalLeaderboardScreen renders top users', (
    WidgetTester tester,
  ) async {
    final user1 = User(
      id: '1',
      displayName: 'Winner',
      totalPoints: 100,
      role: 'user',
      phone: '123',
    );
    final user2 = User(
      id: '2',
      displayName: 'RunnerUp',
      totalPoints: 90,
      role: 'user',
      phone: '456',
    );
    final user3 = User(
      id: '3',
      displayName: 'Third',
      totalPoints: 80,
      role: 'user',
      phone: '789',
    );
    final user4 = User(
      id: '4',
      displayName: 'Common',
      totalPoints: 50,
      role: 'user',
      phone: '000',
    );

    when(
      () => mockLeaderboardBloc.state,
    ).thenReturn(LeaderboardLoaded([user1, user2, user3, user4]));
    when(() => mockLeaderboardBloc.stream).thenAnswer(
      (_) => Stream.value(LeaderboardLoaded([user1, user2, user3, user4])),
    );
    when(() => mockAuthBloc.state).thenReturn(AuthAuthenticated(user4));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.text('Global Leaderboard'), findsOneWidget);
    expect(find.text('Winner'), findsOneWidget);
    expect(find.text('RunnerUp'), findsOneWidget);
    expect(
      find.text('Common'),
      findsNWidgets(2),
    ); // Once in list, once in sticky footer

    // Check Sticky Footer
    expect(find.text('YOUR CURRENT RANK'), findsOneWidget);
  });
}
