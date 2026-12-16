import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Encabezado azul del diseño (pantalla principal con saldo).
/// Deja [overlap] px libres abajo para que una tarjeta se monte encima.
class PrimaryHeader extends StatelessWidget {
  const PrimaryHeader({super.key, required this.child, this.overlap = 40});

  final Widget child;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        MediaQuery.paddingOf(context).top + AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.lg + overlap,
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.textOnPrimary),
        child: IconTheme.merge(
          data: const IconThemeData(color: AppColors.textOnPrimary),
          child: child,
        ),
      ),
    );
  }
}
