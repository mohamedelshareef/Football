import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/squads_repository.dart';

abstract class SquadEvent {}

class LoadMySquads extends SquadEvent {}

class CreateSquad extends SquadEvent {
  final String name;
  final String tournamentId;
  final bool isPublic;
  CreateSquad(this.name, this.tournamentId, {this.isPublic = false});
}

class LoadPublicSquads extends SquadEvent {}

class JoinSquad extends SquadEvent {
  final String code;
  JoinSquad(this.code);
}

abstract class SquadState {}

class SquadInitial extends SquadState {}

class SquadLoading extends SquadState {}

class SquadLoaded extends SquadState {
  final List<Squad> squads;
  SquadLoaded(this.squads);
}

class PublicSquadsLoaded extends SquadState {
  final List<Squad> squads;
  PublicSquadsLoaded(this.squads);
}

class SquadOperationSuccess extends SquadState {
  final Squad squad;
  SquadOperationSuccess(this.squad);
}

class SquadError extends SquadState {
  final String message;
  SquadError(this.message);
}

class SquadBloc extends Bloc<SquadEvent, SquadState> {
  final SquadsRepository repository;

  SquadBloc({required this.repository}) : super(SquadInitial()) {
    on<LoadMySquads>((event, emit) async {
      emit(SquadLoading());
      try {
        final squads = await repository.getMySquads();
        emit(SquadLoaded(squads));
      } catch (e) {
        emit(SquadError(e.toString()));
      }
    });

    on<LoadPublicSquads>((event, emit) async {
      emit(SquadLoading());
      try {
        final squads = await repository.getPublicSquads();
        emit(PublicSquadsLoaded(squads));
      } catch (e) {
        emit(SquadError(e.toString()));
      }
    });

    on<CreateSquad>((event, emit) async {
      emit(SquadLoading());
      try {
        final squad = await repository.createSquad(
          event.name,
          event.tournamentId,
          isPublic: event.isPublic,
        );
        emit(SquadOperationSuccess(squad));
        add(LoadMySquads());
      } catch (e) {
        emit(SquadError(e.toString()));
      }
    });

    on<JoinSquad>((event, emit) async {
      emit(SquadLoading());
      try {
        final squad = await repository.joinSquad(event.code);
        emit(SquadOperationSuccess(squad));
        add(LoadMySquads());
      } catch (e) {
        emit(SquadError(e.toString()));
      }
    });

    on<LeaveSquad>((event, emit) async {
      emit(SquadLoading());
      try {
        await repository.leaveSquad(event.squadId);
        // After leaving, we might want to navigate away or reload.
        // For now, reload my squads (which should exclude the left one)
        add(LoadMySquads());
        // We emit a generic success so UI can react (e.g. navigate to home)
        emit(
          SquadOperationSuccess(
            Squad(id: 'left', name: '', code: '', tournamentId: ''),
          ),
        );
      } catch (e) {
        emit(SquadError(e.toString()));
      }
    });

    on<RemoveMember>((event, emit) async {
      // Optimistic update or reload? Reload is safer.
      try {
        await repository.removeMember(event.squadId, event.userId);
        add(LoadMySquads());
        // We can emit a specific state if needed, but staying in Loaded is usually preferred if we just refresh.
        // However, we are emitting Loading first, so we need to go back to Loaded.
        // LoadMySquads will handle that.
      } catch (e) {
        emit(SquadError(e.toString()));
      }
    });
  }
}

class LeaveSquad extends SquadEvent {
  final String squadId;
  LeaveSquad(this.squadId);
}

class RemoveMember extends SquadEvent {
  final String squadId;
  final String userId;
  RemoveMember(this.squadId, this.userId);
}
