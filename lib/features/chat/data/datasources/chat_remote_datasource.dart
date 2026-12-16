import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/chat_message.dart';
import '../models/chat_message_model.dart';

abstract interface class ChatRemoteDataSource {
  Stream<List<ChatMessage>> watch(String conversationId);

  Future<void> insert({
    required String conversationId,
    required String senderId,
    required ChatSenderRole senderRole,
    required String body,
  });
}

/// Tabla `messages` de Supabase con Realtime.
class SupabaseChatDataSource implements ChatRemoteDataSource {
  const SupabaseChatDataSource(this._client);

  final SupabaseClient _client;

  static const String _table = 'messages';

  @override
  Stream<List<ChatMessage>> watch(String conversationId) {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: true)
        .map((rows) => rows.map(ChatMessageModel.fromJson).toList());
  }

  @override
  Future<void> insert({
    required String conversationId,
    required String senderId,
    required ChatSenderRole senderRole,
    required String body,
  }) async {
    await _client
        .from(_table)
        .insert(
          ChatMessageModel.toInsertJson(
            conversationId: conversationId,
            senderId: senderId,
            senderRole: senderRole,
            body: body,
          ),
        );
  }
}
