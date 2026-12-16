import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/extensions/date_time_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../session/domain/entities/app_user.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../domain/entities/chat_message.dart';
import '../bloc/chat_cubit.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';

/// Chat andinista ↔ rescatista en tiempo real (Supabase Realtime).
class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppUser user = context.read<SessionCubit>().state!;

    return BlocProvider<ChatCubit>(
      create: (_) => sl<ChatCubit>(param1: user)..start(),
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            children: [
              const Text('Chat'),
              Text(
                user.role == UserRole.climber
                    ? 'con el rescatista de guardia'
                    : 'con el andinista',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
        body: const Column(
          children: [
            Expanded(child: _MessageList()),
            _Composer(),
          ],
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList();

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return BlocBuilder<ChatCubit, ChatState>(
      builder: (BuildContext context, ChatState state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.messages.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                state.failure != null
                    ? 'No se pudo conectar al chat.\n${state.failure!.message}'
                    : 'Aún no hay mensajes. Escribe el primero.',
                style: text.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final ChatCubit cubit = context.read<ChatCubit>();
        // Lista invertida: el último mensaje queda abajo y visible.
        final List<ChatMessage> items = state.messages.reversed.toList();

        return Scrollbar(
          child: ListView.builder(
            reverse: true,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            itemCount: items.length,
            itemBuilder: (BuildContext context, int index) {
              final ChatMessage message = items[index];
              final ChatMessage? older = index + 1 < items.length
                  ? items[index + 1]
                  : null;
              final bool newDay =
                  older == null || !_sameDay(older.sentAt, message.sentAt);

              return Column(
                children: [
                  if (newDay) _DaySeparator(date: message.sentAt),
                  if (message.isSystem)
                    SystemMessageTile(message: message)
                  else
                    MessageBubble(
                      message: message,
                      mine: cubit.isMine(message),
                      latest: index == 0,
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  static bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DaySeparator extends StatelessWidget {
  const _DaySeparator({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Text(
        date.formattedDayOrDate('es'),
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      buildWhen: (ChatState a, ChatState b) =>
          a.sending != b.sending || a.sendFailure != b.sendFailure,
      builder: (BuildContext context, ChatState state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.sendFailure != null)
              Container(
                width: double.infinity,
                color: AppColors.dangerSoft,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: Text(
                  'No se pudo enviar: ${state.sendFailure!.message}',
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                ),
              ),
            ChatInput(
              sending: state.sending,
              onSend: context.read<ChatCubit>().send,
            ),
          ],
        );
      },
    );
  }
}
