import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/date_time_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/role_avatar.dart';
import '../../domain/entities/chat_message.dart';

/// Mensaje escrito por una persona. Los propios van a la derecha en azul.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    this.latest = false,
  });

  final ChatMessage message;
  final bool mine;

  /// El mensaje más nuevo del chat: solo su avatar se anima (el rescatista
  /// "habla" por el micrófono); los de mensajes anteriores quedan quietos.
  final bool latest;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Color foreground = mine ? Colors.white : AppColors.textPrimary;
    const Radius r = Radius.circular(AppRadius.lg);

    final Widget bubble = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: r,
            topRight: r,
            bottomLeft: mine ? r : const Radius.circular(4),
            bottomRight: mine ? const Radius.circular(4) : r,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!mine)
              Text(switch (message.senderRole) {
                ChatSenderRole.climber => 'Andinista',
                ChatSenderRole.rescuer => 'Rescatista',
                ChatSenderRole.system => 'Sistema',
              }, style: text.labelMedium?.copyWith(color: AppColors.primary)),
            Text(
              message.body,
              style: text.bodyLarge?.copyWith(color: foreground),
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                message.sentAt.formattedTime,
                style: TextStyle(
                  fontSize: 10,
                  color: foreground.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final Widget? avatar = switch (message.senderRole) {
      _ when mine => null,
      ChatSenderRole.climber => RoleAvatar.climber(size: 28, animate: latest),
      ChatSenderRole.rescuer => RoleAvatar.rescuer(
        size: 28,
        // Quieto, el primer cuadro de "hablando" muestra ondas: sin ellas.
        state: latest ? RoleAvatarState.talking : RoleAvatarState.idle,
        animate: latest,
      ),
      ChatSenderRole.system => null,
    };

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: avatar == null
          ? bubble
          : Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: avatar,
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(child: bubble),
              ],
            ),
    );
  }
}

/// Mensaje del sistema (p. ej. alerta de caída): centrado, con borde de
/// color e ícono, para que no se confunda con lo que escriben las personas.
class SystemMessageTile extends StatelessWidget {
  const SystemMessageTile({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Semantics(
      label: 'Mensaje del sistema',
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.danger),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.danger,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MENSAJE DEL SISTEMA · ${message.sentAt.formattedTime}',
                    style: text.labelMedium?.copyWith(
                      color: AppColors.danger,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.body,
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
