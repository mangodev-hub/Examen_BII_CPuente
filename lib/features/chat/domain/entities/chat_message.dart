import 'package:equatable/equatable.dart';

import '../../../session/domain/entities/app_user.dart';

/// Quién escribió el mensaje. [system] lo genera la app (p. ej. alerta de caída).
enum ChatSenderRole {
  climber,
  rescuer,
  system;

  static ChatSenderRole fromUserRole(UserRole role) {
    return switch (role) {
      UserRole.climber => ChatSenderRole.climber,
      UserRole.rescuer => ChatSenderRole.rescuer,
    };
  }
}

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderRole,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final ChatSenderRole senderRole;
  final String body;
  final DateTime sentAt;

  bool get isSystem => senderRole == ChatSenderRole.system;

  @override
  List<Object?> get props => [
    id,
    conversationId,
    senderId,
    senderRole,
    body,
    sentAt,
  ];
}
