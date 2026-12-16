import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../session/domain/entities/app_user.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/usecases/chat_usecases.dart';

class ChatState extends Equatable {
  const ChatState({
    this.messages = const [],
    this.loading = true,
    this.sending = false,
    this.failure,
    this.sendFailure,
  });

  /// Más antiguo primero.
  final List<ChatMessage> messages;
  final bool loading;
  final bool sending;

  /// No se pudo conectar al chat.
  final Failure? failure;

  /// No se pudo enviar el último mensaje.
  final Failure? sendFailure;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    bool? sending,
    Failure? Function()? failure,
    Failure? Function()? sendFailure,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      sending: sending ?? this.sending,
      failure: failure != null ? failure() : this.failure,
      sendFailure: sendFailure != null ? sendFailure() : this.sendFailure,
    );
  }

  @override
  List<Object?> get props => [messages, loading, sending, failure, sendFailure];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({
    required this._watchMessages,
    required this._sendMessage,
    required this.user,
    required this.conversationId,
  }) : super(const ChatState());

  final WatchMessages _watchMessages;
  final SendMessage _sendMessage;
  final AppUser user;
  final String conversationId;

  StreamSubscription<Either<Failure, List<ChatMessage>>>? _sub;

  void start() {
    _sub ??= _watchMessages(conversationId).listen(
      (Either<Failure, List<ChatMessage>> result) => result.match(
        (Failure f) => emit(state.copyWith(loading: false, failure: () => f)),
        (List<ChatMessage> messages) => emit(
          state.copyWith(
            messages: messages,
            loading: false,
            failure: () => null,
          ),
        ),
      ),
    );
  }

  /// Devuelve `true` si se envió (para limpiar el campo de texto).
  Future<bool> send(String body) async {
    if (state.sending) return false;
    emit(state.copyWith(sending: true, sendFailure: () => null));

    final Either<Failure, Unit> result = await _sendMessage(
      SendMessageParams(
        conversationId: conversationId,
        senderId: user.id,
        senderRole: ChatSenderRole.fromUserRole(user.role),
        body: body,
      ),
    );
    if (isClosed) return false;

    emit(
      state.copyWith(
        sending: false,
        sendFailure: () => result.getLeft().toNullable(),
      ),
    );
    return result.isRight();
  }

  bool isMine(ChatMessage message) => message.senderId == user.id;

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
