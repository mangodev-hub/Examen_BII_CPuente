import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/stream_either.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._remote);

  final ChatRemoteDataSource _remote;

  @override
  Stream<Either<Failure, List<ChatMessage>>> watchMessages(
    String conversationId,
  ) {
    return _remote
        .watch(conversationId)
        // Orden garantizado aunque Realtime entregue filas desordenadas.
        .map(
          (List<ChatMessage> list) =>
              [...list]..sort((a, b) => a.sentAt.compareTo(b.sentAt)),
        )
        .asEither();
  }

  @override
  Future<Either<Failure, Unit>> sendMessage({
    required String conversationId,
    required String senderId,
    required ChatSenderRole senderRole,
    required String body,
  }) async {
    try {
      await _remote.insert(
        conversationId: conversationId,
        senderId: senderId,
        senderRole: senderRole,
        body: body,
      );
      return const Right(unit);
    } catch (e) {
      return Left(mapErrorToFailure(e));
    }
  }
}
