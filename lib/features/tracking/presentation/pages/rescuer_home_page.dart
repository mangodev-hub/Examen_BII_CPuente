import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/extensions/date_time_x.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/info_tile.dart';
import '../../../../core/widgets/quick_actions_card.dart';
import '../../../../core/widgets/role_avatar.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../fall_detection/domain/entities/fall_event.dart';
import '../../../fall_detection/presentation/bloc/fall_alerts_cubit.dart';
import '../../../fall_detection/presentation/widgets/fall_alert_banner.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../weather/presentation/bloc/weather_cubit.dart';
import '../../../weather/presentation/widgets/weather_card.dart';
import '../../domain/entities/climber_position.dart';
import '../bloc/climber_track_cubit.dart';
import '../widgets/altitude_header.dart';

/// Pantalla del rescatista de guardia: alertas, clima y posición en vivo.
class RescuerHomePage extends StatelessWidget {
  const RescuerHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WeatherCubit>(
      // El clima se consulta al abrir la pantalla.
      create: (_) => sl<WeatherCubit>()..load(),
      child: BlocListener<FallAlertsCubit, FallAlertsState>(
        listenWhen: (FallAlertsState prev, FallAlertsState curr) =>
            curr.pending.length > prev.pending.length,
        listener: (_, _) => HapticFeedback.heavyImpact(),
        child: Scaffold(
          body: Scrollbar(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const _Header(),
                  const SizedBox(height: AppSpacing.lg),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _AlertSection(),
                        Builder(
                          builder: (BuildContext context) => SectionHeader(
                            'Clima en su posición',
                            onMore: context.read<WeatherCubit>().load,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const WeatherCard(),
                        const SizedBox(height: AppSpacing.lg),
                        SectionHeader(
                          'Andinista en ruta',
                          onMore: () => context.push(AppRoutes.map),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const _ClimberTiles(),
                      ],
                    ),
                  ),
                  const BottomPadding(),
                ],
              ),
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            currentIndex: 0,
            items: const [
              AppNavItem(icon: Icons.home_rounded, label: 'Inicio'),
              AppNavItem(icon: Icons.map_outlined, label: 'Mapa'),
            ],
            onTap: (int index) {
              if (index == 1) context.push(AppRoutes.map);
            },
            centerIcon: Icons.chat_bubble_rounded,
            centerLabel: 'Chat',
            onCenterTap: () => context.push(AppRoutes.chat),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClimberTrackCubit, ClimberTrackState>(
      builder: (BuildContext context, ClimberTrackState track) {
        final ClimberPosition? latest = track.latest;
        // "En camino": la caída más reciente ya la vio y es de hace poco.
        final bool onTheWay = context.select((FallAlertsCubit c) {
          final FallEvent? last = c.state.events.firstOrNull;
          return last != null &&
              last.status == FallStatus.acknowledgedByRescuer &&
              DateTime.now().difference(last.detectedAt) <
                  AppConstants.rescueWindow;
        });
        final (IconData icon, String label) = switch (track) {
          ClimberTrackState(failure: _?) => (
            Icons.sync_problem_rounded,
            'Sin conexión con el servidor',
          ),
          ClimberTrackState(loading: true) => (
            Icons.sync_rounded,
            'Conectando…',
          ),
          _ when latest == null => (
            Icons.sensors_off_rounded,
            'Esperando la primera posición',
          ),
          _ => (
            Icons.sensors_rounded,
            'Última posición a las ${latest.recordedAt.formattedTime}',
          ),
        };

        return Stack(
          children: [
            // El espacio de abajo mantiene la tarjeta dentro del Stack: si
            // sobresale, esa parte no recibe toques.
            Padding(
              padding: const EdgeInsets.only(bottom: 44),
              child: AltitudeHeader(
                greeting: 'Guardia en el refugio',
                avatar: RoleAvatar.rescuer(
                  state: track.failure != null
                      ? RoleAvatarState.offline
                      : onTheWay
                      ? RoleAvatarState.onTheWay
                      : RoleAvatarState.idle,
                ),
                statusIcon: icon,
                statusLabel: label,
                altitude: latest?.altitude,
                caption: 'Altitud del andinista',
                onExit: context.read<SessionCubit>().exit,
              ),
            ),
            Positioned(
              left: AppSpacing.page,
              right: AppSpacing.page,
              bottom: 0,
              child: QuickActionsCard(
                actions: [
                  QuickAction(
                    icon: Icons.map_rounded,
                    label: 'Mapa',
                    color: AppColors.primary,
                    onTap: () => context.push(AppRoutes.map),
                  ),
                  QuickAction(
                    icon: Icons.chat_bubble_rounded,
                    label: 'Chat',
                    color: AppColors.success,
                    onTap: () => context.push(AppRoutes.chat),
                  ),
                  QuickAction(
                    icon: Icons.refresh_rounded,
                    label: 'Clima',
                    color: AppColors.warning,
                    onTap: context.read<WeatherCubit>().load,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AlertSection extends StatelessWidget {
  const _AlertSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallAlertsCubit, FallAlertsState>(
      builder: (BuildContext context, FallAlertsState state) {
        final List<FallEvent> pending = state.pending;
        if (pending.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: FallAlertBanner(
            event: pending.first,
            pendingCount: pending.length,
            onShowMap: () => context.push(AppRoutes.map),
            onAcknowledge: () =>
                context.read<FallAlertsCubit>().acknowledge(pending.first),
          ),
        );
      },
    );
  }
}

class _ClimberTiles extends StatelessWidget {
  const _ClimberTiles();

  @override
  Widget build(BuildContext context) {
    final ClimberPosition? latest = context.select(
      (ClimberTrackCubit c) => c.state.latest,
    );
    final int pending = context.select(
      (FallAlertsCubit c) => c.state.pending.length,
    );

    return InfoTileGroup(
      tiles: [
        InfoTile(
          icon: Icons.place_rounded,
          title: 'Última posición',
          value: latest == null ? '-' : latest.recordedAt.formattedTime,
          onTap: () => context.push(AppRoutes.map),
        ),
        InfoTile(
          icon: Icons.gps_fixed_rounded,
          title: 'Precisión del GPS',
          value: latest?.accuracy == null
              ? '-'
              : '± ${latest!.accuracy!.round()} m',
          color: AppColors.textSecondary,
          softColor: AppColors.background,
        ),
        InfoTile(
          icon: Icons.personal_injury_rounded,
          title: 'Alertas de caída',
          value: pending == 0 ? 'Ninguna' : '$pending sin revisar',
          color: pending == 0 ? AppColors.success : AppColors.danger,
          softColor: pending == 0
              ? AppColors.successSoft
              : AppColors.dangerSoft,
        ),
      ],
    );
  }
}
