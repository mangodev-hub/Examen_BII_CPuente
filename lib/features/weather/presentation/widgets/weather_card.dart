import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/date_time_x.dart';
import '../../../../core/extensions/num_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/weather_report.dart';
import '../../domain/usecases/get_weather_at_climber.dart';
import '../bloc/weather_cubit.dart';

/// Clima en la posición del andinista (Open-Meteo).
class WeatherCard extends StatelessWidget {
  const WeatherCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: BlocBuilder<WeatherCubit, WeatherState>(
          builder: (BuildContext context, WeatherState state) {
            final WeatherCubit cubit = context.read<WeatherCubit>();
            return AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: switch (state.status) {
                WeatherStatus.failure => _Message(
                  icon: Icons.cloud_off_rounded,
                  color: AppColors.danger,
                  title: 'No se pudo obtener el clima',
                  body: 'Revisa la conexión e inténtalo otra vez.',
                  action: 'Reintentar',
                  onAction: cubit.load,
                ),
                WeatherStatus.noPosition => _Message(
                  icon: Icons.location_searching_rounded,
                  color: AppColors.textSecondary,
                  title: 'Aún no hay posición del andinista',
                  body: 'El clima aparece cuando envíe su primera posición.',
                  action: 'Actualizar',
                  onAction: cubit.load,
                ),
                _ when state.data != null => _Loaded(
                  data: state.data!,
                  loading: state.status == WeatherStatus.loading,
                  onRefresh: cubit.load,
                ),
                _ => const SizedBox(
                  height: 120,
                  child: Center(child: CircularProgressIndicator()),
                ),
              },
            );
          },
        ),
      ),
    );
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.data,
    required this.loading,
    required this.onRefresh,
  });

  final ClimberWeather data;
  final bool loading;
  final VoidCallback onRefresh;

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final WeatherReport r = data.report;

    String n(double? v) => v == null ? '-' : v.round().humanizedCount();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.warningSoft,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                _icon(r.condition),
                color: AppColors.warning,
                size: 30,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r.temperatureC.humanizedCount(decimalDigits: 1)} °C',
                    style: text.headlineSmall?.copyWith(fontFeatures: _tabular),
                  ),
                  Text(
                    'Sensación ${n(r.apparentTemperatureC)} °C · '
                    '${_label(r.condition)}',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Transform.rotate(
              // La flecha apunta hacia donde va el viento.
              angle: ((r.windDirectionDeg ?? 0) + 180) * math.pi / 180,
              child: const Icon(
                Icons.navigation_rounded,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Viento ${n(r.windSpeedKmh)} km/h'
                '${r.windGustsKmh == null ? '' : ' · ráfagas ${n(r.windGustsKmh)} km/h'}',
                style: text.titleMedium?.copyWith(fontFeatures: _tabular),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'En ${data.position.latitude.toStringAsFixed(4)}, '
          '${data.position.longitude.toStringAsFixed(4)} · '
          'consultado a las ${r.observedAt.formattedTime}',
          style: text.labelMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: loading ? null : onRefresh,
            icon: loading
                ? const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Actualizar'),
          ),
        ),
      ],
    );
  }

  static IconData _icon(WeatherCondition c) {
    return switch (c) {
      WeatherCondition.clear => Icons.wb_sunny_rounded,
      WeatherCondition.cloudy => Icons.cloud_rounded,
      WeatherCondition.fog => Icons.foggy,
      WeatherCondition.drizzle || WeatherCondition.rain => Icons.water_drop,
      WeatherCondition.snow => Icons.ac_unit_rounded,
      WeatherCondition.storm => Icons.thunderstorm_rounded,
      WeatherCondition.unknown => Icons.thermostat_rounded,
    };
  }

  static String _label(WeatherCondition c) {
    return switch (c) {
      WeatherCondition.clear => 'Despejado',
      WeatherCondition.cloudy => 'Nublado',
      WeatherCondition.fog => 'Niebla',
      WeatherCondition.drizzle => 'Llovizna',
      WeatherCondition.rain => 'Lluvia',
      WeatherCondition.snow => 'Nieve',
      WeatherCondition.storm => 'Tormenta',
      WeatherCondition.unknown => '-',
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(icon, color: color, size: 36),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: text.titleMedium, textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: onAction,
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(action),
        ),
      ],
    );
  }
}
