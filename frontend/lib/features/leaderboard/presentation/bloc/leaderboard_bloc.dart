import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/leaderboard_repository.dart';
import '../../../auth/data/models/user.dart';

// Events
abstract class LeaderboardEvent {}

class LoadLeaderboard extends LeaderboardEvent {}

// States
abstract class LeaderboardState {}

class LeaderboardInitial extends LeaderboardState {}

class LeaderboardLoading extends LeaderboardState {}

class LeaderboardLoaded extends LeaderboardState {
  final List<User> users;
  LeaderboardLoaded(this.users);
}

class LeaderboardError extends LeaderboardState {
  final String message;
  LeaderboardError(this.message);
}

// Bloc
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  final LeaderboardRepository _repository;

  LeaderboardBloc(this._repository) : super(LeaderboardInitial()) {
    on<LoadLeaderboard>(_onLoadLeaderboard);
  }

  Future<void> _onLoadLeaderboard(
    LoadLeaderboard event,
    Emitter<LeaderboardState> emit,
  ) async {
    emit(LeaderboardLoading());
    try {
      final users = await _repository.getGlobalStandings();
      emit(LeaderboardLoaded(users));
    } catch (e) {
      emit(LeaderboardError(e.toString()));
    }
  }
}
