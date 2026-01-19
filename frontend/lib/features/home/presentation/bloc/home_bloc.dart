import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/home_repository.dart';
import '../../data/models/home_feed_item.dart';

// Events
abstract class HomeEvent {}

class LoadHomeData extends HomeEvent {}

// States
abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<HomeFeedItem> feedItems;

  HomeLoaded({required this.feedItems});
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

// Bloc
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final HomeRepository _repository;

  HomeBloc(this._repository) : super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    emit(HomeLoading());
    try {
      final feedItems = await _repository.getLiveFeed();
      emit(HomeLoaded(feedItems: feedItems));
    } catch (e) {
      emit(HomeError(e.toString()));
    }
  }
}
