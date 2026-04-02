import 'package:equatable/equatable.dart';
import '../../domain/entities/message_entity.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class FetchMessagesRequested extends ChatEvent {
  final String bookId;
  const FetchMessagesRequested(this.bookId);

  @override
  List<Object?> get props => [bookId];
}

class SendMessageRequested extends ChatEvent {
  final String bookId;
  final MessageEntity message;

  const SendMessageRequested(this.bookId, this.message);

  @override
  List<Object?> get props => [bookId, message];
}
