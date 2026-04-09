import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../datasources/chat_remote_datasource.dart';
import '../models/chat_message_model.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<Either<Failure, List<ChatMessageEntity>>> getMessages(String bookId) {
    return remoteDataSource.getMessages(bookId).map(
          (messages) => Right<Failure, List<ChatMessageEntity>>(messages),
        ).handleError((e) {
          return Left<Failure, List<ChatMessageEntity>>(ServerFailure(e.toString()));
        });
  }

  @override
  Future<Either<Failure, void>> sendMessage({
    required String bookId,
    required String message,
    required String senderId,
    required String senderName,
    String? senderPhotoUrl,
  }) async {
    try {
      final model = ChatMessageModel(
        id: '',
        senderId: senderId,
        senderName: senderName,
        senderPhotoUrl: senderPhotoUrl,
        message: message,
        createdAt: DateTime.now(),
      );
      await remoteDataSource.sendMessage(bookId, model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
