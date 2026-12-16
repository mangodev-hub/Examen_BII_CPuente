import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Fila del diseño "Transaction": ícono en cuadro suave, título,
/// valor a color y flecha.
class InfoTile extends StatelessWidget {
  const InfoTile({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.color = AppColors.primary,
    this.softColor = AppColors.primarySoft,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? value;
  final Color color;
  final Color softColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: softColor,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(title, style: text.titleMedium)),
            if (value != null)
              Text(
                value!,
                style: text.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (onTap != null) ...[
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Agrupa varias [InfoTile] en una tarjeta blanca con separadores.
class InfoTileGroup extends StatelessWidget {
  const InfoTileGroup({super.key, required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [];

    for (int i = 0; i < tiles.length; i++) {
      if (i > 0) {
        children.add(
          const Divider(indent: AppSpacing.md, endIndent: AppSpacing.md),
        );
      }
      children.add(tiles[i]);
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
