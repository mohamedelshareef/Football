import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:frontend/core/network/api_client.dart';
import 'package:frontend/features/teams/data/repositories/teams_repository.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  late MockApiClient mockApiClient;
  late TeamsRepository repository;

  setUp(() {
    mockApiClient = MockApiClient();
    repository = TeamsRepository(apiClient: mockApiClient);
  });

  group('TeamsRepository', () {
    final teamJson = {
      'id': 'team1',
      'name': 'My Team',
      'code': '123456',
      'tournamentId': 't1',
      'captainId': 'u1',
      'isPublic': false,
    };

    group('createTeam', () {
      test('calls POST /teams and returns Team', () async {
        // Arrange
        when(
          () => mockApiClient.post(any(), any()),
        ).thenAnswer((_) async => teamJson);

        // Act
        final result = await repository.createTeam('My Team', 't1');

        // Assert
        verify(
          () => mockApiClient.post('/teams', {
            'name': 'My Team',
            'tournamentId': 't1',
            'isPublic': false,
          }),
        ).called(1);
        expect(result, isA<Team>());
        expect(result.id, 'team1');
      });
    });

    group('joinTeam', () {
      test('calls POST /teams/join with code', () async {
        // Arrange
        when(
          () => mockApiClient.post(any(), any()),
        ).thenAnswer((_) async => teamJson);

        // Act
        final result = await repository.joinTeam('123456');

        // Assert
        verify(
          () => mockApiClient.post('/teams/join', {'code': '123456'}),
        ).called(1);
        expect(result.code, '123456');
      });
    });

    group('getMyTeams', () {
      test('returns List<Team> on success', () async {
        // Arrange
        when(
          () => mockApiClient.get(any()),
        ).thenAnswer((_) async => [teamJson]);

        // Act
        final result = await repository.getMyTeams();

        // Assert
        verify(() => mockApiClient.get('/teams/me')).called(1);
        expect(result, isA<List<Team>>());
        expect(result.length, 1);
      });

      test('returns empty list on validation failure (Rule 6)', () async {
        // Arrange
        when(
          () => mockApiClient.get(any()),
        ).thenAnswer((_) async => {'error': 'not a list'});

        // Act
        final result = await repository.getMyTeams();

        // Assert
        expect(result, isEmpty);
      });
    });
  });
}
