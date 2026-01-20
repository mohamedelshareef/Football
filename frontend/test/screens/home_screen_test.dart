import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/features/leaderboard/presentation/bloc/leaderboard_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/home/presentation/screens/home_screen.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:frontend/features/home/presentation/bloc/home_bloc.dart';
import 'package:frontend/features/auth/data/models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../helpers/mock_go_router.dart';

class MockAuthBloc extends Mock implements AuthBloc {}

class MockHomeBloc extends Mock implements HomeBloc {}

class MockLeaderboardBloc extends Mock implements LeaderboardBloc {}

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class FakeAuthEvent extends Fake implements AuthEvent {}

class FakeHomeEvent extends Fake implements HomeEvent {}

void main() {
  late MockAuthBloc mockAuthBloc;
  late MockHomeBloc mockHomeBloc;
  late MockLeaderboardBloc mockLeaderboardBloc;
  late MockFlutterSecureStorage mockStorage;
  late MockGoRouter mockGoRouter;

  setUpAll(() {
    registerFallbackValue(FakeAuthEvent());
    registerFallbackValue(FakeHomeEvent());
  });

  setUp(() {
    mockAuthBloc = MockAuthBloc();
    mockHomeBloc = MockHomeBloc();
    mockLeaderboardBloc = MockLeaderboardBloc();
    mockStorage = MockFlutterSecureStorage();
    mockGoRouter = MockGoRouter();

    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([AuthInitial()]));
    when(
      () => mockHomeBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([HomeLoading()]));
    when(
      () => mockLeaderboardBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([LeaderboardLoading()]));

    when(
      () => mockStorage.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'true'); // Tutorial seen
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: mockAuthBloc),
            BlocProvider<HomeBloc>.value(value: mockHomeBloc),
            BlocProvider<LeaderboardBloc>.value(value: mockLeaderboardBloc),
          ],
          child: HomeScreen(storage: mockStorage),
        ),
      ),
    );
  }

  testWidgets('HomeScreen renders correctly', (WidgetTester tester) async {
    final user = User(
      id: '1',
      phone: '123',
      displayName: 'HomeUser',
      role: 'user',
    );
    when(() => mockAuthBloc.state).thenReturn(AuthAuthenticated(user));
    when(
      () => mockAuthBloc.stream,
    ).thenAnswer((_) => Stream.value(AuthAuthenticated(user)));
    when(() => mockHomeBloc.state).thenReturn(HomeLoaded(feedItems: const []));
    when(
      () => mockLeaderboardBloc.state,
    ).thenReturn(LeaderboardLoaded(const []));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump(); // Run microtasks
    await tester.pump(
      const Duration(milliseconds: 500),
    ); // Allow for animations if any

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('HomeUser'), findsOneWidget);
    expect(find.text('FEATURED MATCH'), findsOneWidget);
  });
}
