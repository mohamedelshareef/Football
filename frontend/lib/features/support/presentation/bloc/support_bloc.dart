import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/support_repository.dart';

// Events
abstract class SupportEvent {}

class CreateTicket extends SupportEvent {
  final String subject;
  final String message;
  CreateTicket(this.subject, this.message);
}

class LoadMyTickets extends SupportEvent {}

class LoadAllTickets extends SupportEvent {} // Admin

class ResolveTicket extends SupportEvent {
  final String id;
  ResolveTicket(this.id);
}

// States
abstract class SupportState {}

class SupportInitial extends SupportState {}

class SupportLoading extends SupportState {}

class SupportLoaded extends SupportState {
  final List<SupportTicket> tickets;
  SupportLoaded(this.tickets);
}

class SupportOperationSuccess extends SupportState {
  final String message;
  SupportOperationSuccess(this.message);
}

class SupportError extends SupportState {
  final String message;
  SupportError(this.message);
}

class SupportBloc extends Bloc<SupportEvent, SupportState> {
  final SupportRepository repository;

  SupportBloc({required this.repository}) : super(SupportInitial()) {
    on<LoadMyTickets>((event, emit) async {
      emit(SupportLoading());
      try {
        final tickets = await repository.getMyTickets();
        emit(SupportLoaded(tickets));
      } catch (e) {
        emit(SupportError(e.toString()));
      }
    });

    on<CreateTicket>((event, emit) async {
      emit(SupportLoading());
      try {
        await repository.createTicket(event.subject, event.message);
        emit(SupportOperationSuccess('Ticket submitted successfully'));
        add(LoadMyTickets());
      } catch (e) {
        emit(SupportError(e.toString()));
      }
    });

    on<LoadAllTickets>((event, emit) async {
      emit(SupportLoading());
      try {
        final tickets = await repository.getAllTickets();
        emit(SupportLoaded(tickets));
      } catch (e) {
        emit(SupportError(e.toString()));
      }
    });

    on<ResolveTicket>((event, emit) async {
      emit(SupportLoading());
      try {
        await repository.updateTicketStatus(event.id, 'RESOLVED');
        emit(SupportOperationSuccess('Ticket resolved'));
        add(LoadAllTickets());
      } catch (e) {
        emit(SupportError(e.toString()));
      }
    });
  }
}
