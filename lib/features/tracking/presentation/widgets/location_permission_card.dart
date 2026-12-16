import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/location_access.dart';

/// Se muestra cuando el andinista negó la ubicación (o el GPS está apagado):
/// explica para qué se necesita y ofrece arreglarlo. La app sigue abierta.
class LocationPermissionCard extends StatelessWidget {
  const LocationPermissionCard({
    super.key,
    required this.access,
    required this.onFix,
  });

  final LocationAccess? access;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    final (String title, String action) = switch (access) {
      LocationAccess.serviceDisabled => ('El GPS está apagado', 'Activar GPS'),
      LocationAccess.deniedForever => ('Ubicación bloqueada', 'Abrir ajustes'),
      _ => ('Necesitamos tu ubicación', 'Permitir ubicación'),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.location_off_rounded, color: AppColors.warning),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: text.titleMedium)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Tu ubicación se envía cada 15 segundos al rescatista de guardia '
            'en el refugio. Sin ella no podrá ver dónde estás en el mapa ni '
            'llegar a ti si sufres una caída.',
            style: text.bodyMedium?.copyWith(color: AppColors.textPrimary),
          ),
          if (access == LocationAccess.deniedForever) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Actívala en Ajustes › Permisos › Ubicación.',
              style: text.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: onFix,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.warning,
              foregroundColor: AppColors.textPrimary,
              minimumSize: const Size.fromHeight(46),
            ),
            icon: const Icon(Icons.my_location_rounded),
            label: Text(action),
          ),
        ],
      ),
    );
  }
}
