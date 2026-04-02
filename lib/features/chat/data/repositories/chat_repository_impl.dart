import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;

  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<Either<Failure, List<MessageEntity>>> getMessages(String bookId) {
    return remoteDataSource.getMessages(bookId).map(
      (messages) => Right<Failure, List<MessageEntity>>(messages),
    ).handleError((e) {
      return Left<Failure, List<MessageEntity>>(ServerFailure(e.toString()));
    });
  }

  @override
  Future<Either<Failure, void>> sendMessage(String bookId, MessageEntity message) async {
    try {
      final model = MessageModel.fromEntity(message);
      await remoteDataSource.sendMessage(bookId, model);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
