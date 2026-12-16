import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/date_time_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/acceleration_reading.dart';
import '../../domain/entities/fall_event.dart';

/// Aviso rojo en la pantalla del rescatista cuando llega una alerta de caída.
class FallAlertBanner extends StatelessWidget {
  const FallAlertBanner({
    super.key,
    required this.event,
    required this.pendingCount,
    required this.onShowMap,
    required this.onAcknowledge,
  });

  final FallEvent event;
  final int pendingCount;
  final VoidCallback onShowMap;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    const TextStyle onRed = TextStyle(color: Colors.white);

    final String where = event.hasPosition
        ? '${event.latitude!.toStringAsFixed(5)}, '
              '${event.longitude!.toStringAsFixed(5)}'
              '${event.altitude == null ? '' : ' · ${event.altitude!.round()} m'}'
        : 'Posición no disponible';

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          boxShadow: [
            BoxShadow(
              color: AppColors.danger.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '¡Posible caída del andinista!',
                    style: text.titleMedium?.merge(onRed),
                  ),
                ),
                if (event.source == SensorSource.simulated)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: const Text(
                      'SIMULADA',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'No respondió a la cuenta regresiva. '
              'Detectada a las ${event.detectedAt.formattedTime}.',
              style: text.bodyMedium?.merge(onRed),
            ),
            const SizedBox(height: 2),
            Text(
              where,
              style: text.bodyMedium
                  ?.merge(onRed)
                  .copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
            if (pendingCount > 1)
              Text(
                '+${pendingCount - 1} alertas sin revisar',
                style: text.labelMedium?.merge(onRed),
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onShowMap,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.danger,
                      minimumSize: const Size.fromHeight(44),
                    ),
                    icon: const Icon(Icons.map_rounded, size: 18),
                    label: const Text('Ver en mapa'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onAcknowledge,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: const Text('Enterado'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
