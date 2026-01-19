import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/features/matches/data/repositories/matches_repository.dart';
import 'package:frontend/features/matches/data/models/match.dart';
import 'package:frontend/features/matches/data/models/match_dtos.dart';

class MockApiClient extends Mock implements ApiClient {}

class FakeUpdateMatchDto extends Fake implements UpdateMatchDto {}

void main() {
  late MockApiClient mockApiClient;
  late MatchesRepository repository;

  setUpAll(() {
    registerFallbackValue(FakeUpdateMatchDto());
  });

  setUp(() {
    mockApiClient = MockApiClient();
    repository = MatchesRepository(apiClient: mockApiClient);
  });

  group('MatchesRepository', () {
    const tournamentId = 'test-tournament-id';

    // Sample response data
    final matchJson = {
      'id': 'match1',
      'tournamentId': tournamentId,
      'homeTeam': {
        'id': 't1',
        'name': 'Team A',
        'code': 'TA',
        'tournamentId': tournamentId,
      },
      'awayTeam': {
        'id': 't2',
        'name': 'Team B',
        'code': 'TB',
        'tournamentId': tournamentId,
      },
      'homeScore': 0,
      'awayScore': 0,
      'startTime': DateTime.now().toIso8601String(),
      'status': 'SCHEDULED',
    };

    group('getMatches', () {
      test('returns list of TournamentMatch when call is successful', () async {
        // Arrange
        when(
          () => mockApiClient.get(any()),
        ).thenAnswer((_) async => [matchJson]);

        // Act
        final result = await repository.getMatches(tournamentId);

        // Assert
        verify(
          () => mockApiClient.get('/matches?tournamentId=$tournamentId'),
        ).called(1);
        expect(result, isA<List<TournamentMatch>>());
        expect(result.length, 1);
        expect(result.first.id, 'match1');
      });

      test(
        'returns empty list when response is not a list (Rule 6 Safe Guard)',
        () async {
          // Arrange
          when(
            () => mockApiClient.get(any()),
          ).thenAnswer((_) async => {'error': 'not a list'});

          // Act
          final result = await repository.getMatches(tournamentId);

          // Assert
          verify(
            () => mockApiClient.get('/matches?tournamentId=$tournamentId'),
          ).called(1);
          expect(result, isEmpty);
        },
      );
    });

    group('predictMatch', () {
      test('calls POST /predictions with correct data', () async {
        // Arrange
        when(
          () => mockApiClient.post(any(), any()),
        ).thenAnswer((_) async => {});

        // Act
        await repository.predictMatch('match1', 2, 1, isJoker: true);

        // Assert
        verify(
          () => mockApiClient.post('/predictions', {
            'matchId': 'match1',
            'homeScore': 2,
            'awayScore': 1,
            'isJoker': true,
          }),
        ).called(1);
      });
    });

    group('updateMatch', () {
      test('calls PATCH /matches/:id with dto json', () async {
        // Arrange
        when(
          () => mockApiClient.patch(any(), any()),
        ).thenAnswer((_) async => {});
        final dto = UpdateMatchDto(status: 'LIVE', homeScore: 1);

        // Act
        await repository.updateMatch('match1', dto);

        // Assert
        verify(
          () => mockApiClient.patch('/matches/match1', dto.toJson()),
        ).called(1);
      });
    });
  });
}
