import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/acceleration_reading.dart';

/// Indica siempre si la lectura en pantalla es REAL o SIMULADA.
/// Mismo tamaño y lugar en ambos casos: solo cambian texto, ícono y color.
class SensorSourceBadge extends StatelessWidget {
  const SensorSourceBadge({super.key, required this.source});

  final SensorSource source;

  @override
  Widget build(BuildContext context) {
    final (
      String label,
      IconData icon,
      Color color,
      Color soft,
    ) = switch (source) {
      SensorSource.real => (
        'LECTURA REAL · acelerómetro',
        Icons.sensors_rounded,
        AppColors.success,
        AppColors.successSoft,
      ),
      SensorSource.simulated => (
        'LECTURA SIMULADA · simulador',
        Icons.science_rounded,
        AppColors.warning,
        AppColors.warningSoft,
      ),
    };

    return Semantics(
      liveRegion: true,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: color, width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
