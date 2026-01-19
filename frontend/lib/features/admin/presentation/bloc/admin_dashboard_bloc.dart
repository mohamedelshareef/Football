import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/admin_dashboard_repository.dart';

// Events
abstract class AdminDashboardEvent {}

class LoadDashboardStats extends AdminDashboardEvent {}

// State
abstract class AdminDashboardState {}

class AdminDashboardInitial extends AdminDashboardState {}

class AdminDashboardLoading extends AdminDashboardState {}

class AdminDashboardLoaded extends AdminDashboardState {
  final AdminDashboardStats stats;
  AdminDashboardLoaded(this.stats);
}

class AdminDashboardError extends AdminDashboardState {
  final String message;
  AdminDashboardError(this.message);
}

// Bloc
class AdminDashboardBloc
    extends Bloc<AdminDashboardEvent, AdminDashboardState> {
  final AdminDashboardRepository _repository;

  AdminDashboardBloc(this._repository) : super(AdminDashboardInitial()) {
    on<LoadDashboardStats>(_onLoadStats);
  }

  Future<void> _onLoadStats(
    LoadDashboardStats event,
    Emitter<AdminDashboardState> emit,
  ) async {
    emit(AdminDashboardLoading());
    try {
      final stats = await _repository.getDashboardStats();
      emit(AdminDashboardLoaded(stats));
    } catch (e) {
      emit(AdminDashboardError('Failed to load dashboard stats'));
    }
  }
}
