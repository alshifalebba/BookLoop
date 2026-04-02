import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class GetMessagesUseCase {
  final ChatRepository repository;
  GetMessagesUseCase(this.repository);

  Stream<Either<Failure, List<MessageEntity>>> call(String bookId) {
    return repository.getMessages(bookId);
  }
}

class SendMessageUseCase {
  final ChatRepository repository;
  SendMessageUseCase(this.repository);

  Future<Either<Failure, void>> call(String bookId, MessageEntity message) async {
    return await repository.sendMessage(bookId, message);
  }
}
