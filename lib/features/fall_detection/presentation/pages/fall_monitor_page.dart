import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/num_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_step_tile.dart';
import '../../domain/entities/acceleration_reading.dart';
import '../../domain/services/fall_detector.dart';
import '../bloc/fall_monitor_cubit.dart';
import '../widgets/acceleration_chart.dart';
import '../widgets/sensor_simulator_panel.dart';
import '../widgets/sensor_source_badge.dart';

/// Lectura en vivo del acelerómetro y del patrón de caída.
///
/// La pantalla es idéntica con el sensor real o el simulador: solo consume
/// lecturas. La etiqueta superior dice de dónde vienen.
class FallMonitorPage extends StatefulWidget {
  const FallMonitorPage({super.key});

  @override
  State<FallMonitorPage> createState() => _FallMonitorPageState();
}

class _FallMonitorPageState extends State<FallMonitorPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detector de caídas'),
        actions: [
          TextButton.icon(
            onPressed: () => showSensorSimulatorSheet(context),
            icon: const Icon(Icons.tune_rounded, size: 20),
            label: const Text('Simulador'),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: BlocBuilder<FallMonitorCubit, FallMonitorState>(
        builder: (BuildContext context, FallMonitorState state) {
          return Scrollbar(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.sm,
                AppSpacing.page,
                BottomPadding.of(context),
              ),
              children: [
                Center(child: SensorSourceBadge(source: state.source)),
                const SizedBox(height: AppSpacing.md),
                _MagnitudeCard(state: state),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader('Últimos 3 segundos'),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: AccelerationChart(
                      values: state.history,
                      capacity: FallMonitorCubit.historyLength,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader('Patrón de caída'),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: _FallSteps(state: state),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Con el teléfono quieto la lectura ronda 9,8 m/s² '
                  '(gravedad). Una caída se ve como un instante cerca de 0 '
                  '(en el aire) seguido de un golpe fuerte.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MagnitudeCard extends StatelessWidget {
  const _MagnitudeCard({required this.state});

  final FallMonitorState state;

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final AccelerationReading? reading = state.reading;
    final String magnitude = reading == null
        ? '-'
        : reading.magnitude.humanizedCount(decimalDigits: 2);
    final Color soft = AppColors.textOnPrimary.withValues(alpha: 0.8);

    String axis(double? v) =>
        v == null ? '-' : v.humanizedCount(decimalDigits: 1);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        children: [
          Text(
            'Aceleración total · incluye gravedad',
            style: text.bodyMedium?.copyWith(color: soft),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                magnitude,
                style: text.displaySmall?.copyWith(
                  color: Colors.white,
                  fontSize: 44,
                  fontFeatures: _tabular,
                ),
              ),
              const SizedBox(width: 6),
              Text('m/s²', style: text.titleMedium?.copyWith(color: soft)),
            ],
          ),
          if (state.failure != null)
            Text(
              state.failure!.message,
              style: text.bodyMedium?.copyWith(color: Colors.white),
              textAlign: TextAlign.center,
            )
          else
            _PhaseChip(state: state),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final (String name, double? value) in [
                ('X', reading?.x),
                ('Y', reading?.y),
                ('Z', reading?.z),
              ])
                Text(
                  '$name  ${axis(value)}',
                  style: text.labelMedium?.copyWith(
                    color: soft,
                    fontFeatures: _tabular,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({required this.state});

  final FallMonitorState state;

  @override
  Widget build(BuildContext context) {
    final String label = switch (state.status) {
      FallMonitorStatus.idle => 'Sin iniciar',
      FallMonitorStatus.countdown => 'Posible caída · esperando respuesta',
      FallMonitorStatus.sendingAlert => 'Avisando al rescatista…',
      FallMonitorStatus.alertSent => 'Alerta enviada al rescatista',
      FallMonitorStatus.alertFailed => 'No se pudo enviar la alerta',
      FallMonitorStatus.monitoring => switch (state.phase) {
        FallPhase.stable => 'Estable',
        FallPhase.freeFall => 'En el aire',
        FallPhase.awaitingImpact => 'Esperando golpe',
        FallPhase.fallDetected => 'Posible caída',
      },
    };

    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _FallSteps extends StatelessWidget {
  const _FallSteps({required this.state});

  final FallMonitorState state;

  @override
  Widget build(BuildContext context) {
    const FallDetectorConfig config = FallDetectorConfig();
    final (
      StepStatus air,
      StepStatus hit,
      StepStatus confirm,
    ) = switch (state.status) {
      FallMonitorStatus.countdown || FallMonitorStatus.sendingAlert => (
        StepStatus.done,
        StepStatus.done,
        StepStatus.inProgress,
      ),
      FallMonitorStatus.alertSent || FallMonitorStatus.alertFailed => (
        StepStatus.done,
        StepStatus.done,
        StepStatus.failed,
      ),
      _ => switch (state.phase) {
        FallPhase.freeFall => (
          StepStatus.inProgress,
          StepStatus.pending,
          StepStatus.pending,
        ),
        FallPhase.awaitingImpact => (
          StepStatus.done,
          StepStatus.inProgress,
          StepStatus.pending,
        ),
        _ => (StepStatus.pending, StepStatus.pending, StepStatus.pending),
      },
    };

    final String freeFall = config.freeFallThreshold.humanizedCount();
    final String impact = config.impactThreshold.humanizedCount();

    return Column(
      children: [
        StatusStepTile(
          number: 1,
          label: 'En el aire · menos de $freeFall m/s²',
          status: air,
        ),
        const Divider(),
        StatusStepTile(
          number: 2,
          label: 'Golpe fuerte · más de $impact m/s²',
          status: hit,
        ),
        const Divider(),
        StatusStepTile(
          number: 3,
          label: 'El andinista confirma si está bien',
          status: confirm,
        ),
      ],
    );
  }
}
