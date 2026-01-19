import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/matches_repository.dart';

import '../../data/models/match.dart'; // Import for TournamentMatch
import '../../data/models/match_dtos.dart';

abstract class MatchEvent {}

class LoadMatches extends MatchEvent {
  final String tournamentId;
  LoadMatches(this.tournamentId);
}

abstract class MatchState {}

class MatchInitial extends MatchState {}

class MatchLoading extends MatchState {}

class MatchLoaded extends MatchState {
  final List<TournamentMatch> matches;
  MatchLoaded(this.matches);
}

class MatchError extends MatchState {
  final String message;
  MatchError(this.message);
}

class CreateMatch extends MatchEvent {
  final String tournamentId;
  final String homeTeam;
  final String awayTeam;
  final DateTime startTime;
  CreateMatch({
    required this.tournamentId,
    required this.homeTeam,
    required this.awayTeam,
    required this.startTime,
  });
}

class UpdateMatch extends MatchEvent {
  final String matchId;
  final String homeTeamName;
  final String awayTeamName;
  final DateTime startTime;
  final int? homeScore;
  final int? awayScore;
  final String status;

  UpdateMatch({
    required this.matchId,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.startTime,
    this.homeScore,
    this.awayScore,
    required this.status,
  });
}

class UpdateMatchResult extends MatchEvent {
  final String matchId;
  final int homeScore;
  final int awayScore;
  final String status;
  UpdateMatchResult({
    required this.matchId,
    required this.homeScore,
    required this.awayScore,
    required this.status,
  });
}

class UpdateMatchMetadata extends MatchEvent {
  final String matchId;
  final UpdateMatchDto data;
  UpdateMatchMetadata({required this.matchId, required this.data});
}

class MatchOperationSuccess extends MatchState {
  final String message;
  MatchOperationSuccess(this.message);
}

class MatchBloc extends Bloc<MatchEvent, MatchState> {
  final MatchesRepository repository;

  MatchBloc({required this.repository}) : super(MatchInitial()) {
    on<LoadMatches>((event, emit) async {
      // ... existing
      emit(MatchLoading());
      try {
        final matches = await repository.getMatches(event.tournamentId);
        emit(MatchLoaded(matches));
      } catch (e) {
        emit(MatchError(e.toString()));
      }
    });

    on<CreateMatch>((event, emit) async {
      emit(MatchLoading());
      try {
        await repository.createMatch(
          event.tournamentId,
          event.homeTeam,
          event.awayTeam,
          event.startTime,
        );
        emit(MatchOperationSuccess('Match Created Successfully'));
        add(LoadMatches(event.tournamentId));
      } catch (e) {
        emit(MatchError(e.toString()));
      }
    });

    on<UpdateMatch>((event, emit) async {
      emit(MatchLoading());
      try {
        // Use repository.updateMatch with a map, or create a specific method.
        // Assuming we map it to updateMatch generic method for now.
        final updateDto = UpdateMatchDto(
          homeTeamName: event.homeTeamName,
          startTime: event.startTime,
          homeScore: event.homeScore,
          awayScore: event.awayScore,
          status: event.status,
        );
        await repository.updateMatch(event.matchId, updateDto);
        emit(MatchOperationSuccess('Match Updated Successfully'));
      } catch (e) {
        emit(MatchError(e.toString()));
      }
    });

    on<UpdateMatchResult>((event, emit) async {
      emit(MatchLoading());
      try {
        await repository.updateMatchResult(
          event.matchId,
          event.homeScore,
          event.awayScore,
          event.status,
        );
        emit(MatchOperationSuccess('Result Updated Successfully'));
        // We might not know tournamentId here to reload?
        // Typically update happens in detail view or list.
        // If we need reload, we pass tournamentId or refetch.
        // For now, Success state is enough for UI to decide.
      } catch (e) {
        emit(MatchError(e.toString()));
      }
    });

    on<UpdateMatchMetadata>((event, emit) async {
      emit(MatchLoading());
      try {
        await repository.updateMatch(event.matchId, event.data);
        emit(MatchOperationSuccess('Match Updated Successfully'));
      } catch (e) {
        emit(MatchError(e.toString()));
      }
    });
  }
}
