import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/chat_message.dart';
import '../repositories/chat_repository.dart';

/// Params: id de la conversación.
class WatchMessages implements StreamUseCase<List<ChatMessage>, String> {
  const WatchMessages(this._repository);

  final ChatRepository _repository;

  @override
  Stream<Either<Failure, List<ChatMessage>>> call(String conversationId) {
    return _repository.watchMessages(conversationId);
  }
}

class SendMessage implements UseCase<Unit, SendMessageParams> {
  const SendMessage(this._repository);

  final ChatRepository _repository;

  static const int maxLength = 1000;

  @override
  Future<Either<Failure, Unit>> call(SendMessageParams params) async {
    final String body = params.body.trim();
    if (body.isEmpty) {
      return const Left(ValidationFailure('Escribe un mensaje'));
    }
    if (body.length > maxLength) {
      return const Left(ValidationFailure('El mensaje es muy largo'));
    }
    return _repository.sendMessage(
      conversationId: params.conversationId,
      senderId: params.senderId,
      senderRole: params.senderRole,
      body: body,
    );
  }
}

class SendMessageParams extends Equatable {
  const SendMessageParams({
    required this.conversationId,
    required this.senderId,
    required this.senderRole,
    required this.body,
  });

  final String conversationId;
  final String senderId;
  final ChatSenderRole senderRole;
  final String body;

  @override
  List<Object?> get props => [conversationId, senderId, senderRole, body];
}
