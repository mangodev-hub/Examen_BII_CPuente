import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/usecases/chat_usecases.dart';

/// Campo para escribir y botón de enviar.
class ChatInput extends StatefulWidget {
  const ChatInput({super.key, required this.sending, required this.onSend});

  final bool sending;

  /// Devuelve `true` si se envió, para limpiar el campo.
  final Future<bool> Function(String body) onSend;

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_controller.text.trim().isEmpty || widget.sending) return;
    if (await widget.onSend(_controller.text)) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    // Con el teclado abierto `padding.bottom` es 0; sin él respeta la barra.
    final double bottom = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm + bottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              maxLength: SendMessage.maxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Escribe un mensaje',
                fillColor: AppColors.background,
                counterText: '',
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ListenableBuilder(
            listenable: _controller,
            builder: (BuildContext context, _) {
              final bool canSend =
                  _controller.text.trim().isNotEmpty && !widget.sending;
              return IconButton.filled(
                onPressed: canSend ? _send : null,
                tooltip: 'Enviar',
                style: IconButton.styleFrom(minimumSize: const Size.square(48)),
                icon: widget.sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
              );
            },
          ),
        ],
      ),
    );
  }
}
