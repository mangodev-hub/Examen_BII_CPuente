import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppNavItem {
  const AppNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Barra inferior del diseño: íconos simples con un punto bajo el activo
/// y un botón central cuadrado azul (acción principal).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.centerIcon,
    required this.centerLabel,
    required this.onCenterTap,
    this.centerColor = AppColors.primary,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final IconData centerIcon;
  final String centerLabel;
  final VoidCallback onCenterTap;
  final Color centerColor;

  @override
  Widget build(BuildContext context) {
    assert(
      items.isNotEmpty && items.length.isEven,
      'Mismo número de ítems a cada lado del botón central',
    );
    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.only(
        top: AppSpacing.sm,
        bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (int i = 0; i < items.length ~/ 2; i++) _item(i),
          Expanded(child: _center()),
          for (int i = items.length ~/ 2; i < items.length; i++) _item(i),
        ],
      ),
    );
  }

  Widget _item(int index) {
    final bool selected = index == currentIndex;
    final AppNavItem item = items[index];

    return Expanded(
      child: Semantics(
        label: item.label,
        selected: selected,
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(index),
          child: SizedBox(
            height: 56,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  item.icon,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(height: 4),
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const CircleAvatar(
                    radius: 2.5,
                    backgroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _center() {
    // heightFactor: sin él, Center ocupa todo el alto disponible y la
    // barra se come la pantalla.
    return Center(
      heightFactor: 1,
      child: Semantics(
        label: centerLabel,
        button: true,
        child: Material(
          color: centerColor,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: InkWell(
            onTap: onCenterTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox.square(
              dimension: 56,
              child: Icon(centerIcon, color: Colors.white, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
