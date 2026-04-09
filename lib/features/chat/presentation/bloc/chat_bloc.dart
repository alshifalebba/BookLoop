import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/entities/chat_message_entity.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;
  final AuthRepository authRepository;
  StreamSubscription? _subscription;

  ChatBloc({required this.repository, required this.authRepository}) : super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
    on<_OnMessagesReceived>((event, emit) => emit(ChatLoaded(event.messages)));
    on<_OnChatError>((event, emit) => emit(ChatError(event.message)));
  }

  Future<void> _onLoadMessages(LoadMessages event, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    await _subscription?.cancel();
    
    _subscription = repository.getMessages(event.bookId).listen(
      (result) {
        result.fold(
          (failure) => add(_OnChatError(failure.message)),
          (messages) => add(_OnMessagesReceived(messages)),
        );
      },
    );
  }

  Future<void> _onSendMessage(SendMessage event, Emitter<ChatState> emit) async {
    if (event.text.trim().isEmpty) return;

    final userResult = await authRepository.getCurrentUser();
    await userResult.fold(
      (failure) async => emit(ChatError('Authentication required to chat.')),
      (user) async {
        await repository.sendMessage(
          bookId: event.bookId,
          message: event.text.trim(),
          senderId: user.uid,
          senderName: user.name,
          senderPhotoUrl: user.photoUrl,
        );
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

// Internal event classes for handling stream listener results back into BLoC state
class _OnMessagesReceived extends ChatEvent {
  final List<ChatMessageEntity> messages;
  const _OnMessagesReceived(this.messages);
}
class _OnChatError extends ChatEvent {
  final String message;
  const _OnChatError(this.message);
}
