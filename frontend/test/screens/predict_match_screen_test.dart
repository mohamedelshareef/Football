import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/matches/presentation/screens/predict_match_screen.dart';
import 'package:frontend/features/matches/data/repositories/matches_repository.dart';
import 'package:frontend/features/matches/data/models/match.dart';
import '../helpers/mock_go_router.dart';

class MockMatchesRepository extends Mock implements MatchesRepository {}

void main() {
  late MockMatchesRepository mockMatchesRepository;
  late MockGoRouter mockGoRouter;

  setUp(() {
    mockMatchesRepository = MockMatchesRepository();
    mockGoRouter = MockGoRouter();
  });

  Widget createWidgetUnderTest(TournamentMatch match) {
    return MaterialApp(
      home: MockGoRouterProvider(
        goRouter: mockGoRouter,
        child: RepositoryProvider<MatchesRepository>.value(
          value: mockMatchesRepository,
          child: PredictMatchScreen(match: match),
        ),
      ),
    );
  }

  testWidgets('PredictMatchScreen renders and allows score change', (
    WidgetTester tester,
  ) async {
    final match = TournamentMatch(
      id: '1',
      homeTeam: MatchTeam(id: '1', name: 'USA'),
      awayTeam: MatchTeam(id: '2', name: 'England'),
      startTime: DateTime.now().add(const Duration(hours: 2)), // Future
      status: 'SCHEDULED',
      tournamentId: '123',
    );

    await tester.pumpWidget(createWidgetUnderTest(match));
    await tester.pump();

    expect(find.text('USA'), findsOneWidget);
    expect(find.text('England'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2)); // Initial 0-0

    // Increase score
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('PredictMatchScreen shows locked state', (
    WidgetTester tester,
  ) async {
    final match = TournamentMatch(
      id: '1',
      homeTeam: MatchTeam(id: '1', name: 'USA'),
      awayTeam: MatchTeam(id: '2', name: 'England'),
      startTime: DateTime.now().subtract(const Duration(minutes: 1)), // Past
      status: 'SCHEDULED',
      tournamentId: '123',
    );

    await tester.pumpWidget(createWidgetUnderTest(match));
    await tester.pump();

    expect(find.text('PREDICTIONS LOCKED'), findsOneWidget);
  });
}
