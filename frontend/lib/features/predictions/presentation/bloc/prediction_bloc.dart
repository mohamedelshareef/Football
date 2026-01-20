import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/prediction.dart';
import '../../data/repositories/predictions_repository.dart';

// Events
abstract class PredictionEvent extends Equatable {
  const PredictionEvent();
  @override
  List<Object> get props => [];
}

class LoadMyPredictions extends PredictionEvent {}

// States
abstract class PredictionState extends Equatable {
  const PredictionState();
  @override
  List<Object> get props => [];
}

class PredictionInitial extends PredictionState {}

class PredictionLoading extends PredictionState {}

class PredictionLoaded extends PredictionState {
  final List<Prediction> predictions;

  const PredictionLoaded(this.predictions);

  @override
  List<Object> get props => [predictions];
}

class PredictionError extends PredictionState {
  final String message;

  const PredictionError(this.message);

  @override
  List<Object> get props => [message];
}

// Bloc
class PredictionBloc extends Bloc<PredictionEvent, PredictionState> {
  final PredictionsRepository repository;

  PredictionBloc({required this.repository}) : super(PredictionInitial()) {
    on<LoadMyPredictions>(_onLoadMyPredictions);
  }

  Future<void> _onLoadMyPredictions(
    LoadMyPredictions event,
    Emitter<PredictionState> emit,
  ) async {
    emit(PredictionLoading());
    try {
      final predictions = await repository.getMyPredictions();
      emit(PredictionLoaded(predictions));
    } catch (e) {
      emit(PredictionError(e.toString()));
    }
  }
}
