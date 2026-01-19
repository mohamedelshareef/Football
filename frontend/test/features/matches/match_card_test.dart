import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/matches/presentation/widgets/match_card.dart';
import 'package:frontend/features/matches/data/models/match.dart';
import 'package:frontend/features/teams/data/repositories/teams_repository.dart';

void main() {
  group('MatchCard', () {
    final match = TournamentMatch(
      id: 'm1',
      tournamentId: 't1',
      homeTeam: MatchTeam(id: 'h1', name: 'Home FC'),
      awayTeam: MatchTeam(id: 'a1', name: 'Away United'),
      homeScore: 1,
      awayScore: 2,
      startTime: DateTime.now(),
      status: 'FINISHED',
    );

    testWidgets('renders team names and score', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MatchCard(match: match, onTap: () {}),
          ),
        ),
      );

      expect(find.text('Home FC'), findsOneWidget);
      expect(find.text('Away United'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MatchCard(
              match: match,
              onTap: () {
                tapped = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byType(MatchCard));
      expect(tapped, isTrue);
    });
  });
}
