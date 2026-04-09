import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/chat_message_entity.dart';

abstract class ChatRepository {
  /// Returns a real-time stream of messages for a specific book.
  Stream<Either<Failure, List<ChatMessageEntity>>> getMessages(String bookId);

  /// Sends a new message to the book's chat room.
  Future<Either<Failure, void>> sendMessage({
    required String bookId,
    required String message,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
  });
}
