import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/num_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../bloc/fall_monitor_cubit.dart';
import 'acceleration_chart.dart';
import 'sensor_simulator_panel.dart';
import 'sensor_source_badge.dart';

/// Lectura del acelerómetro en vivo, en la pantalla del andinista.
/// Igual con el sensor real o el simulador; la etiqueta dice cuál es.
class LiveSensorCard extends StatelessWidget {
  const LiveSensorCard({super.key, required this.onOpenDetail});

  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: BlocBuilder<FallMonitorCubit, FallMonitorState>(
        builder: (BuildContext context, FallMonitorState state) {
          final String magnitude = state.reading == null
              ? '-'
              : state.reading!.magnitude.humanizedCount(decimalDigits: 2);

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: SensorSourceBadge(source: state.source),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Aceleración total · incluye gravedad',
                            style: text.labelMedium,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                magnitude,
                                style: text.displaySmall?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text('m/s²', style: text.bodyMedium),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (state.failure != null)
                      Flexible(
                        child: Text(
                          state.failure!.message,
                          style: text.bodyMedium?.copyWith(
                            color: AppColors.danger,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 90,
                  child: AccelerationChart(
                    values: state.history,
                    capacity: FallMonitorCubit.historyLength,
                    height: 90,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showSensorSimulatorSheet(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Simulador'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: onOpenDetail,
                        icon: const Icon(Icons.insights_rounded, size: 18),
                        label: const Text('Ver detalle'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
