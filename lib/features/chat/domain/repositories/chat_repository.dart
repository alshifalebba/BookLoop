import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Stream<Either<Failure, List<MessageEntity>>> getMessages(String bookId);
  Future<Either<Failure, void>> sendMessage(String bookId, MessageEntity message);
}
