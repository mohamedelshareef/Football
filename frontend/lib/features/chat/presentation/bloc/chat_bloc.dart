import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/chat_repository.dart';

// Events
abstract class ChatEvent {}

class LoadMessages extends ChatEvent {
  final String teamId;
  LoadMessages(this.teamId);
}

class SendMessage extends ChatEvent {
  final String teamId;
  final String content;
  SendMessage(this.teamId, this.content);
}

class StartPolling extends ChatEvent {
  final String teamId;
  StartPolling(this.teamId);
}

class StopPolling extends ChatEvent {}

// States
abstract class ChatState {}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<ChatMessage> messages;
  ChatLoaded(this.messages);
}

class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
}

// Bloc
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _repository;
  Timer? _pollingTimer;

  ChatBloc(this._repository) : super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
    on<StartPolling>(_onStartPolling);
    on<StopPolling>(_onStopPolling);
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatLoaded) {
      emit(ChatLoading());
    }
    try {
      final messages = await _repository.getMessages(event.teamId);
      emit(ChatLoaded(messages));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _repository.sendMessage(event.teamId, event.content);
      // Optimistic update or refresh? Let's refresh for consistency for now
      add(LoadMessages(event.teamId));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  void _onStartPolling(StartPolling event, Emitter<ChatState> emit) {
    _pollingTimer?.cancel();
    // Immediate load
    add(LoadMessages(event.teamId));
    // Poll every 5 seconds
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      add(LoadMessages(event.teamId));
    });
  }

  void _onStopPolling(StopPolling event, Emitter<ChatState> emit) {
    _pollingTimer?.cancel();
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
