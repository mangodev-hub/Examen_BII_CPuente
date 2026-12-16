import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_message.dart';

abstract interface class ChatRepository {
  /// Historial completo en orden (más antiguo primero). Emite de nuevo con
  /// cada mensaje nuevo, sin recargar.
  Stream<Either<Failure, List<ChatMessage>>> watchMessages(
    String conversationId,
  );

  Future<Either<Failure, Unit>> sendMessage({
    required String conversationId,
    required String senderId,
    required ChatSenderRole senderRole,
    required String body,
  });
}
