import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/features/teams/presentation/screens/public_leagues_screen.dart';
import 'package:frontend/features/teams/presentation/bloc/team_bloc.dart';
import 'package:frontend/features/teams/data/repositories/teams_repository.dart';

// Mocks
class MockTeamBloc extends Mock implements TeamBloc {}

void main() {
  late MockTeamBloc mockTeamBloc;

  setUp(() {
    mockTeamBloc = MockTeamBloc();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<TeamBloc>(
        create: (_) => mockTeamBloc,
        child: const PublicLeaguesScreen(),
      ),
    );
  }

  group('PublicLeaguesScreen', () {
    testWidgets('renders loading state', (tester) async {
      when(() => mockTeamBloc.state).thenReturn(TeamLoading());
      // Stub stream for loading state as well
      when(
        () => mockTeamBloc.stream,
      ).thenAnswer((_) => Stream.value(TeamLoading()));

      await tester.pumpWidget(createWidgetUnderTest());
      // Initial pump
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders empty state', (tester) async {
      when(() => mockTeamBloc.state).thenReturn(PublicTeamsLoaded(const []));
      when(
        () => mockTeamBloc.stream,
      ).thenAnswer((_) => Stream.value(PublicTeamsLoaded(const [])));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle(); // Allow animations

      expect(find.text('No public leagues found.'), findsOneWidget);
    });

    testWidgets('renders list of teams', (tester) async {
      final List<Team> teams = [
        Team(
          id: '1',
          name: 'Premier League',
          code: 'PL123',
          tournamentId: 't1',
          captainId: 'c1',
          isPublic: true,
        ),
        Team(
          id: '2',
          name: 'La Liga',
          code: 'LL456',
          tournamentId: 't1',
          captainId: 'c2',
          isPublic: true,
        ),
      ];

      when(() => mockTeamBloc.state).thenReturn(PublicTeamsLoaded(teams));
      when(
        () => mockTeamBloc.stream,
      ).thenAnswer((_) => Stream.value(PublicTeamsLoaded(teams)));

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Premier League'), findsOneWidget);
      expect(find.text('La Liga'), findsOneWidget);
      expect(find.text('JOIN'), findsNWidgets(2));
    });
  });
}
