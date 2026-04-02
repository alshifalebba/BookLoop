import 'package:equatable/equatable.dart';

class MessageEntity extends Equatable {
  final String id;
  final String text;
  final String senderId;
  final String senderName;
  final String senderImage;
  final DateTime createdAt;

  const MessageEntity({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderName,
    required this.senderImage,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        text,
        senderId,
        senderName,
        senderImage,
        createdAt,
      ];
}
