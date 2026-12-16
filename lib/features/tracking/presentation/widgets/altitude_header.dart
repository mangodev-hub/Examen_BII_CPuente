import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/num_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/primary_header.dart';

/// Encabezado azul con la altitud como cifra principal
/// (equivalente al saldo "$20,000" del diseño).
class AltitudeHeader extends StatelessWidget {
  const AltitudeHeader({
    super.key,
    required this.greeting,
    required this.statusLabel,
    required this.statusIcon,
    required this.altitude,
    required this.caption,
    required this.onExit,
    this.avatar,
    this.action,
  });

  final String greeting;
  final String statusLabel;
  final IconData statusIcon;

  /// `null` mientras no haya un reporte de GPS.
  final double? altitude;
  final String caption;
  final Widget? action;

  /// Avatar del rol, a la izquierda del saludo.
  final Widget? avatar;

  /// Botón "Salir": vuelve a la pantalla de inicio.
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String altitudeText = altitude == null
        ? '- m'
        : '${altitude!.round().humanizedCount()} m';

    return PrimaryHeader(
      child: Column(
        children: [
          Row(
            children: [
              if (avatar != null) ...[
                avatar!,
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                child: Text(
                  greeting,
                  style: text.titleMedium?.copyWith(color: Colors.white),
                ),
              ),
              TextButton.icon(
                onPressed: onExit,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: const Text('Salir'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(statusIcon, size: 16),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  statusLabel,
                  style: text.labelMedium?.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            altitudeText,
            style: text.displaySmall?.copyWith(
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              color: AppColors.textOnPrimary.withValues(alpha: 0.8),
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Botón contorneado blanco ("Add Money" en el diseño).
class HeaderPillButton extends StatelessWidget {
  const HeaderPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 1.2),
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
    );
  }
}
