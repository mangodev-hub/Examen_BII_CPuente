import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Título de sección con flecha opcional ("Transaction →" en el diseño).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onMore});

  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (onMore != null)
          IconButton(
            onPressed: onMore,
            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.textPrimary,
            ),
          ),
      ],
    );
  }
}
