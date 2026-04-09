import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => [];
}

class LoadMessages extends ChatEvent {
  final String bookId;
  const LoadMessages(this.bookId);
  @override
  List<Object?> get props => [bookId];
}

class SendMessage extends ChatEvent {
  final String bookId;
  final String text;
  const SendMessage({required this.bookId, required this.text});
  @override
  List<Object?> get props => [bookId, text];
}
