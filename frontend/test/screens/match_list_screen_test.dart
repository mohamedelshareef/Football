import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/matches/presentation/screens/match_list_screen.dart';
import 'package:frontend/features/matches/presentation/bloc/match_bloc.dart';
import 'package:frontend/features/matches/data/models/match.dart';
import '../helpers/mock_go_router.dart';

class MockMatchBloc extends Mock implements MatchBloc {}

class FakeMatchEvent extends Fake implements MatchEvent {}

void main() {
  late MockMatchBloc mockMatchBloc;
  late MockGoRouter mockGoRouter;

  setUpAll(() {
    registerFallbackValue(FakeMatchEvent());
  });

  setUp(() {
    mockMatchBloc = MockMatchBloc();
    mockGoRouter = MockGoRouter();
    when(
      () => mockMatchBloc.stream,
    ).thenAnswer((_) => Stream.fromIterable([MatchLoading()]));
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: BlocProvider<MatchBloc>.value(
          value: mockMatchBloc,
          child: const MatchListScreen(tournamentId: '123'),
        ),
      ),
    );
  }

  testWidgets('MatchListScreen renders matches', (WidgetTester tester) async {
    final match = TournamentMatch(
      id: '1',
      homeTeam: MatchTeam(id: '1', name: 'USA'),
      awayTeam: MatchTeam(id: '2', name: 'England'),
      startTime: DateTime.now(),
      status: 'SCHEDULED',
      tournamentId: '123',
    );
    when(() => mockMatchBloc.state).thenReturn(MatchLoaded([match]));
    when(
      () => mockMatchBloc.stream,
    ).thenAnswer((_) => Stream.value(MatchLoaded([match])));

    await tester.pumpWidget(createWidgetUnderTest());
    await tester.pump();

    expect(find.text('USA'), findsOneWidget);
    expect(find.text('England'), findsOneWidget);
    expect(find.text('MATCH CENTER'), findsOneWidget);
  });
}
