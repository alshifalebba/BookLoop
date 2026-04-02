import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/chat_usecases.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetMessagesUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;

  ChatBloc({
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
  }) : super(ChatInitial()) {
    on<FetchMessagesRequested>(_onFetchMessagesRequested);
    on<SendMessageRequested>(_onSendMessageRequested);
  }

  Future<void> _onFetchMessagesRequested(
    FetchMessagesRequested event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    await emit.forEach(
      getMessagesUseCase(event.bookId),
      onData: (result) => result.fold(
        (failure) => ChatError(failure.message),
        (messages) => ChatLoaded(messages),
      ),
      onError: (error, stackTrace) => ChatError(error.toString()),
    );
  }

  Future<void> _onSendMessageRequested(
    SendMessageRequested event,
    Emitter<ChatState> emit,
  ) async {
    await sendMessageUseCase(event.bookId, event.message);
  }
}
