import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/tournaments/presentation/screens/tournament_select_screen.dart';
import 'package:frontend/features/tournaments/presentation/bloc/tournament_bloc.dart';
import 'package:frontend/features/tournaments/data/models/tournament.dart';
import 'package:frontend/features/auth/presentation/bloc/auth_bloc.dart';
import '../helpers/mock_go_router.dart';

class MockTournamentBloc extends Mock implements TournamentBloc {}

class MockAuthBloc extends Mock implements AuthBloc {}

class FakeTournamentEvent extends Fake implements TournamentEvent {}

class FakeAuthEvent extends Fake implements AuthEvent {}

void main() {
  late MockTournamentBloc mockTournamentBloc;
  late MockAuthBloc mockAuthBloc;
  late MockGoRouter mockGoRouter;

  setUpAll(() {
    registerFallbackValue(FakeTournamentEvent());
    registerFallbackValue(FakeAuthEvent());
  });

  setUp(() {
    mockTournamentBloc = MockTournamentBloc();
    mockAuthBloc = MockAuthBloc();
    mockGoRouter = MockGoRouter();

    when(
      () => mockTournamentBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([TournamentLoading()]));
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
            BlocProvider<TournamentBloc>.value(value: mockTournamentBloc),
            BlocProvider<AuthBloc>.value(value: mockAuthBloc),
          ],
          child: const TournamentSelectScreen(),
        ),
      ),
    );
  }

  testWidgets('TournamentSelectScreen renders list', (
    WidgetTester tester,
  ) async {
    final tournaments = [
      Tournament(
        id: '1',
        name: 'FIFA World Cup',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      ),
      Tournament(
        id: '2',
        name: 'UEFA Champions League',
        startDate: DateTime.now(),
        endDate: DateTime.now(),
      ),
    ];
    when(
      () => mockTournamentBloc.state,
    ).thenReturn(TournamentLoaded(tournaments));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.text('FIFA World Cup'), findsOneWidget); // Featured
    expect(find.text('UEFA Champions League'), findsOneWidget); // Secondary
    expect(find.text('Select Arena'), findsOneWidget);
  });
}
