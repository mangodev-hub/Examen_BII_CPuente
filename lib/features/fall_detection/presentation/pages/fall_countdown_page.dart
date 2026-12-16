import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/role_avatar.dart';
import '../bloc/fall_monitor_cubit.dart';
import '../widgets/sensor_source_badge.dart';

/// "¿Estás bien?" con cuenta regresiva antes de avisar al rescatista.
/// Un teléfono que se cae de la mochila también parece una caída.
class FallCountdownPage extends StatelessWidget {
  const FallCountdownPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FallMonitorCubit, FallMonitorState>(
      listenWhen: (FallMonitorState prev, FallMonitorState curr) {
        return prev.status != curr.status ||
            prev.secondsLeft != curr.secondsLeft;
      },
      listener: (BuildContext context, FallMonitorState state) {
        if (state.status == FallMonitorStatus.countdown) {
          HapticFeedback.heavyImpact();
        }
        final bool done =
            state.status == FallMonitorStatus.monitoring ||
            state.status == FallMonitorStatus.idle;
        // Al "Salir" el router ya reemplazó las páginas: no hay que cerrar.
        final NavigatorState navigator = Navigator.of(context);
        if (done &&
            (ModalRoute.of(context)?.isCurrent ?? false) &&
            navigator.canPop()) {
          navigator.pop();
        }
      },
      builder: (BuildContext context, FallMonitorState state) {
        return PopScope(
          // Hay que elegir: "Estoy bien" o pedir ayuda.
          canPop: false,
          child: Scaffold(
            backgroundColor: AppColors.surface,
            body: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.page,
                MediaQuery.paddingOf(context).top + AppSpacing.md,
                AppSpacing.page,
                BottomPadding.of(context, minimum: AppSpacing.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: SensorSourceBadge(source: state.source)),
                  Expanded(
                    child: switch (state.status) {
                      FallMonitorStatus.sendingAlert => const _ResultBody(
                        icon: Icons.cloud_upload_rounded,
                        color: AppColors.primary,
                        soft: AppColors.primarySoft,
                        title: 'Avisando al rescatista…',
                        body: 'Guardando el evento con tu posición.',
                      ),
                      FallMonitorStatus.alertSent => const _ResultBody(
                        icon: Icons.campaign_rounded,
                        color: AppColors.danger,
                        soft: AppColors.dangerSoft,
                        title: 'Avisamos al rescatista',
                        body:
                            'El rescatista de guardia recibió la alerta con tu '
                            'posición. Mantente donde estás si puedes.',
                      ),
                      FallMonitorStatus.alertFailed => _ResultBody(
                        icon: Icons.cloud_off_rounded,
                        color: AppColors.warning,
                        soft: AppColors.warningSoft,
                        title: 'No se pudo avisar al rescatista',
                        body:
                            '${state.alertFailure?.message ?? 'Sin conexión'}. '
                            'Vuelve a intentarlo o usa el chat.',
                      ),
                      _ => _CountdownBody(
                        secondsLeft: state.secondsLeft,
                        total: context
                            .read<FallMonitorCubit>()
                            .confirmationSeconds,
                      ),
                    },
                  ),
                  ..._actions(context, state),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _actions(BuildContext context, FallMonitorState state) {
    final FallMonitorCubit cubit = context.read<FallMonitorCubit>();

    switch (state.status) {
      case FallMonitorStatus.sendingAlert:
        return const [SizedBox(height: 64)];
      case FallMonitorStatus.alertSent:
        return [
          FilledButton(
            onPressed: cubit.closeAlert,
            child: const Text('Entendido'),
          ),
        ];
      case FallMonitorStatus.alertFailed:
        return [
          FilledButton.icon(
            onPressed: cubit.retryAlert,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size.fromHeight(64),
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: cubit.closeAlert,
            child: const Text('Cerrar'),
          ),
        ];
      default:
        break;
    }

    return [
      FilledButton.icon(
        onPressed: cubit.imOk,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
        icon: const Icon(Icons.check_circle_rounded),
        label: const Text('Estoy bien', style: TextStyle(fontSize: 18)),
      ),
      const SizedBox(height: AppSpacing.md),
      OutlinedButton.icon(
        onPressed: cubit.requestHelp,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.danger,
          side: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
        icon: const Icon(Icons.sos_rounded),
        label: const Text('Necesito ayuda'),
      ),
    ];
  }
}

class _CountdownBody extends StatelessWidget {
  const _CountdownBody({required this.secondsLeft, required this.total});

  final int secondsLeft;
  final int total;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox.square(
          dimension: 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: total == 0 ? 0 : secondsLeft / total),
                duration: const Duration(milliseconds: 900),
                builder: (_, double value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: AppColors.danger,
                  backgroundColor: AppColors.dangerSoft,
                ),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$secondsLeft',
                      style: text.displaySmall?.copyWith(
                        fontSize: 64,
                        color: AppColors.danger,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text('segundos', style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        // El avatar va junto al título (no encima) para no robar alto a la
        // pantalla en teléfonos pequeños: aquí no hay scroll.
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const RoleAvatar.climber(
              size: 48,
              state: RoleAvatarState.fallAlert,
            ),
            const SizedBox(width: AppSpacing.md),
            Flexible(
              child: Text(
                '¿Estás bien?',
                style: text.headlineSmall,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Detectamos una posible caída. Si no respondes, '
          'avisaremos al rescatista de guardia.',
          style: text.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({
    required this.icon,
    required this.color,
    required this.soft,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final Color soft;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 64,
          backgroundColor: soft,
          child: Icon(icon, size: 64, color: color),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.sm),
        Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
      ],
    );
  }
}
