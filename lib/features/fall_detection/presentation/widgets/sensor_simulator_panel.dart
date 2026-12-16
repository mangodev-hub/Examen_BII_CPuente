import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/num_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../data/datasources/simulated_accelerometer_datasource.dart';
import '../bloc/sensor_simulator_cubit.dart';

/// Abre el panel del simulador encima de la pantalla actual, que se sigue
/// viendo detrás sin cambiar.
Future<void> showSensorSimulatorSheet(BuildContext context) {
  FocusManager.instance.primaryFocus?.unfocus();

  return showModalBottomSheet<void>(
    context: context,
    barrierColor: Colors.black26,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    // Alto según el contenido; si no cabe, el panel se desplaza.
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => const SensorSimulatorPanel(),
  );
}

/// Interruptor real ↔ simulado, deslizador de lectura y "Simular caída".
class SensorSimulatorPanel extends StatelessWidget {
  const SensorSimulatorPanel({super.key});

  static const double _min = SimulatedAccelerometerDataSourceImpl.minMagnitude;
  static const double _max = SimulatedAccelerometerDataSourceImpl.maxMagnitude;
  static const double _gravity = SimulatedAccelerometerDataSourceImpl.gravity;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return BlocBuilder<SensorSimulatorCubit, SensorSimulatorState>(
      builder: (BuildContext context, SensorSimulatorState state) {
        final SensorSimulatorCubit cubit = context.read<SensorSimulatorCubit>();
        final bool on = state.isSimulated;

        return Scrollbar(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              0,
              AppSpacing.page,
              BottomPadding.of(context, minimum: AppSpacing.lg),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Simulador del sensor', style: text.titleLarge),
                const SizedBox(height: AppSpacing.md),

                // ---- Interruptor ----
                Material(
                  color: on ? AppColors.warningSoft : AppColors.background,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: SwitchListTile(
                    value: on,
                    onChanged: cubit.setSimulated,
                    activeThumbColor: AppColors.warning,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                    title: Text(
                      on ? 'Modo simulado' : 'Sensor real',
                      style: text.titleMedium,
                    ),
                    subtitle: Text(
                      on
                          ? 'Las lecturas salen del simulador'
                          : 'Las lecturas salen del acelerómetro',
                      style: text.bodyMedium,
                    ),
                    secondary: Icon(
                      on ? Icons.science_rounded : Icons.sensors_rounded,
                      color: on ? AppColors.warning : AppColors.success,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ---- Deslizador ----
                Row(
                  children: [
                    Expanded(
                      child: Text('Lectura simulada', style: text.titleMedium),
                    ),
                    Text(
                      '${state.magnitude.humanizedCount(decimalDigits: 1)} m/s²',
                      style: text.titleMedium?.copyWith(
                        color: on ? AppColors.primary : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: state.magnitude,
                  min: _min,
                  max: _max,
                  divisions: 400,
                  label:
                      '${state.magnitude.humanizedCount(decimalDigits: 1)} m/s²',
                  onChanged: on ? cubit.setMagnitude : null,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0 · en el aire', style: text.labelMedium),
                    TextButton(
                      onPressed: on ? () => cubit.setMagnitude(_gravity) : null,
                      child: Text(
                        'Reposo ${_gravity.humanizedCount(decimalDigits: 1)}',
                      ),
                    ),
                    Text('40 · golpe', style: text.labelMedium),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // ---- Simular caída ----
                FilledButton.icon(
                  onPressed: on ? cubit.simulateFall : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                  ),
                  icon: const Icon(Icons.personal_injury_rounded),
                  label: const Text('Simular caída'),
                ),
                if (!on) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Activa el modo simulado para usar el deslizador '
                    'y simular una caída.',
                    style: text.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
