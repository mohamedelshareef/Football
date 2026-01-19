import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/tournaments_repository.dart';
import '../../data/models/tournament.dart';

abstract class TournamentEvent {}

class LoadTournaments extends TournamentEvent {}

class CreateTournament extends TournamentEvent {
  final String name;
  final String startDate;
  final String endDate;
  CreateTournament({
    required this.name,
    required this.startDate,
    required this.endDate,
  });
}

class UpdateTournament extends TournamentEvent {
  final Tournament tournament;
  UpdateTournament(this.tournament);
}

abstract class TournamentState {}

class TournamentInitial extends TournamentState {}

class TournamentLoading extends TournamentState {}

class TournamentLoaded extends TournamentState {
  final List<Tournament> tournaments;
  TournamentLoaded(this.tournaments);
}

class TournamentOperationSuccess extends TournamentState {
  final String message;
  TournamentOperationSuccess(this.message);
}

class TournamentError extends TournamentState {
  final String message;
  TournamentError(this.message);
}

class TournamentBloc extends Bloc<TournamentEvent, TournamentState> {
  final TournamentsRepository repository;

  TournamentBloc({required this.repository}) : super(TournamentInitial()) {
    on<LoadTournaments>((event, emit) async {
      emit(TournamentLoading());
      try {
        final tournaments = await repository.getTournaments();
        emit(TournamentLoaded(tournaments));
      } catch (e) {
        emit(TournamentError(e.toString()));
      }
    });

    on<CreateTournament>((event, emit) async {
      emit(TournamentLoading());
      try {
        await repository.createTournament(
          event.name,
          event.startDate,
          event.endDate,
        );
        emit(TournamentOperationSuccess('Tournament Created Successfully'));
        add(LoadTournaments()); // Refresh list
      } catch (e) {
        emit(TournamentError(e.toString()));
      }
    });

    on<DeleteTournament>((event, emit) async {
      emit(TournamentLoading());
      try {
        await repository.deleteTournament(event.id);
        emit(TournamentOperationSuccess('Tournament Deleted Successfully'));
        add(LoadTournaments());
      } catch (e) {
        emit(TournamentError(e.toString()));
      }
    });

    on<UpdateTournament>((event, emit) async {
      emit(TournamentLoading());
      try {
        await repository.updateTournament(event.tournament);
        emit(TournamentOperationSuccess('Tournament Updated Successfully'));
        add(LoadTournaments());
      } catch (e) {
        emit(TournamentError(e.toString()));
      }
    });
  }
}

class DeleteTournament extends TournamentEvent {
  final String id;
  DeleteTournament(this.id);
}
