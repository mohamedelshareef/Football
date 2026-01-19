import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/admin_users_repository.dart';
import '../../../auth/data/models/user.dart';

abstract class AdminUsersEvent {}

class LoadUsers extends AdminUsersEvent {
  final bool refresh;
  LoadUsers({this.refresh = false});
}

class UpdateUserRole extends AdminUsersEvent {
  final String userId;
  final String role;
  UpdateUserRole(this.userId, this.role);
}

abstract class AdminUsersState {}

class AdminUsersInitial extends AdminUsersState {}

class AdminUsersLoading extends AdminUsersState {}

class AdminUsersLoaded extends AdminUsersState {
  final List<User> users;
  AdminUsersLoaded(this.users);
}

class AdminUsersError extends AdminUsersState {
  final String message;
  AdminUsersError(this.message);
}

class AdminUsersBloc extends Bloc<AdminUsersEvent, AdminUsersState> {
  final AdminUsersRepository repository;

  AdminUsersBloc({required this.repository}) : super(AdminUsersInitial()) {
    on<LoadUsers>((event, emit) async {
      emit(AdminUsersLoading());
      try {
        final users = await repository.getAllUsers();
        emit(AdminUsersLoaded(users));
      } catch (e) {
        emit(AdminUsersError(e.toString()));
      }
    });

    on<UpdateUserRole>((event, emit) async {
      try {
        await repository.updateUserRole(event.userId, event.role);
        add(LoadUsers(refresh: true));
      } catch (e) {
        emit(AdminUsersError(e.toString()));
        // Re-load to restore state
        add(LoadUsers());
      }
    });
  }
}
