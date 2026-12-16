import '../../domain/entities/chat_message.dart';

/// Fila de la tabla `messages`.
abstract final class ChatMessageModel {
  static ChatMessage fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      conversationId: json['conversation_id'] as String,
      senderId: json['sender_id'] as String,
      senderRole: ChatSenderRole.values.byName(json['sender_role'] as String),
      body: json['body'] as String,
      sentAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }

  static Map<String, dynamic> toInsertJson({
    required String conversationId,
    required String senderId,
    required ChatSenderRole senderRole,
    required String body,
  }) {
    return {
      'conversation_id': conversationId,
      'sender_id': senderId,
      'sender_role': senderRole.name,
      'body': body,
    };
  }
}
