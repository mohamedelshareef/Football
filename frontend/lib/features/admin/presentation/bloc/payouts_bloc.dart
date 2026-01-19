import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/payouts_repository.dart';
import '../../domain/entities/payout.dart';

abstract class PayoutsEvent {}

class LoadPayouts extends PayoutsEvent {}

class ProcessPayout extends PayoutsEvent {
  final String id;
  final String status;
  ProcessPayout(this.id, this.status);
}

abstract class PayoutsState {}

class PayoutsInitial extends PayoutsState {}

class PayoutsLoading extends PayoutsState {}

class PayoutsLoaded extends PayoutsState {
  final List<Payout> payouts;
  PayoutsLoaded(this.payouts);
}

class PayoutsError extends PayoutsState {
  final String message;
  PayoutsError(this.message);
}

class PayoutsActionSuccess extends PayoutsState {
  final String message;
  PayoutsActionSuccess(this.message);
}

class PayoutsBloc extends Bloc<PayoutsEvent, PayoutsState> {
  final PayoutsRepository repository;

  PayoutsBloc({required this.repository}) : super(PayoutsInitial()) {
    on<LoadPayouts>((event, emit) async {
      emit(PayoutsLoading());
      try {
        final payouts = await repository.getPayouts();
        emit(PayoutsLoaded(payouts));
      } catch (e) {
        emit(PayoutsError(e.toString()));
      }
    });

    on<ProcessPayout>((event, emit) async {
      // We don't want to replace the list with loading, maybe show overlay?
      // For simplicity, we just reload after success.
      try {
        await repository.processPayout(event.id, event.status);
        emit(PayoutsActionSuccess('Payout processed successfully'));
        add(LoadPayouts());
      } catch (e) {
        emit(PayoutsError(e.toString()));
      }
    });
  }
}
