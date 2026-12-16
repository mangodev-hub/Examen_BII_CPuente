import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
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
import '../../../fall_detection/presentation/widgets/live_sensor_card.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../bloc/location_sharing_cubit.dart';
import '../widgets/altitude_header.dart';
import '../widgets/location_permission_card.dart';

/// Pantalla del andinista. El envío de posiciones y la vigilancia de caídas
/// los arranca `SessionListener` al entrar; aquí solo se muestran.
class ClimberHomePage extends StatefulWidget {
  const ClimberHomePage({super.key});

  @override
  State<ClimberHomePage> createState() => _ClimberHomePageState();
}

class _ClimberHomePageState extends State<ClimberHomePage> {
  // Al volver de los ajustes del teléfono, revisar si ya dio el permiso.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => context.read<LocationSharingCubit>().recheck(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle; // Crearlo ya.
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scrollbar(
        child: SingleChildScrollView(
          child: BlocBuilder<LocationSharingCubit, LocationSharingState>(
            builder: (BuildContext context, LocationSharingState sharing) {
              return Column(
                children: [
                  _Header(sharing: sharing),
                  const SizedBox(height: AppSpacing.lg),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.page,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (sharing.status == SharingStatus.blocked) ...[
                          LocationPermissionCard(
                            access: sharing.access,
                            onFix: context
                                .read<LocationSharingCubit>()
                                .fixAccess,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                        ],
                        const SectionHeader('Sensor de caídas'),
                        const SizedBox(height: AppSpacing.sm),
                        LiveSensorCard(
                          onOpenDetail: () =>
                              context.push(AppRoutes.fallMonitor),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const SectionHeader('Mi ubicación'),
                        const SizedBox(height: AppSpacing.sm),
                        _LocationTiles(sharing: sharing),
                      ],
                    ),
                  ),
                  const BottomPadding(),
                ],
              );
            },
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
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.sharing});

  final LocationSharingState sharing;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String label) = switch (sharing.status) {
      SharingStatus.sharing when sharing.failure != null => (
        Icons.sync_problem_rounded,
        'Sin conexión · reintentando',
      ),
      SharingStatus.sharing => (
        Icons.my_location_rounded,
        'Compartiendo ubicación cada 15 s',
      ),
      SharingStatus.blocked => (
        Icons.location_disabled_rounded,
        'Ubicación sin permiso',
      ),
      SharingStatus.checking || SharingStatus.idle => (
        Icons.location_searching_rounded,
        'Preparando ubicación…',
      ),
    };

    return Stack(
      children: [
        // El espacio de abajo mantiene la tarjeta dentro del Stack: si
        // sobresale, esa parte no recibe toques.
        Padding(
          padding: const EdgeInsets.only(bottom: 44),
          child: AltitudeHeader(
            greeting: 'Hola, andinista',
            avatar: RoleAvatar.climber(
              // Igual que la etiqueta: "Sin conexión" si falla el envío.
              state:
                  sharing.status == SharingStatus.sharing &&
                      sharing.failure != null
                  ? RoleAvatarState.offline
                  : AppConstants.isNightHour(DateTime.now().hour)
                  ? RoleAvatarState.headlamp
                  : RoleAvatarState.idle,
            ),
            statusIcon: icon,
            statusLabel: label,
            altitude: sharing.lastPosition?.altitude,
            caption: sharing.lastPosition == null
                ? 'Altitud actual'
                : 'Altitud actual · enviada a las '
                      '${sharing.lastPosition!.recordedAt.formattedTime}',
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
                icon: Icons.chat_bubble_rounded,
                label: 'Chat',
                color: AppColors.primary,
                onTap: () => context.push(AppRoutes.chat),
              ),
              QuickAction(
                icon: Icons.map_rounded,
                label: 'Mapa',
                color: AppColors.success,
                onTap: () => context.push(AppRoutes.map),
              ),
              QuickAction(
                icon: Icons.personal_injury_rounded,
                label: 'Caídas',
                color: AppColors.danger,
                onTap: () => context.push(AppRoutes.fallMonitor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocationTiles extends StatelessWidget {
  const _LocationTiles({required this.sharing});

  final LocationSharingState sharing;

  @override
  Widget build(BuildContext context) {
    final bool on = sharing.status == SharingStatus.sharing;

    return InfoTileGroup(
      tiles: [
        InfoTile(
          icon: Icons.gps_fixed_rounded,
          title: 'GPS',
          value: on ? 'Activo' : 'Inactivo',
          color: on ? AppColors.success : AppColors.textSecondary,
          softColor: on ? AppColors.successSoft : AppColors.background,
        ),
        InfoTile(
          icon: Icons.cloud_upload_rounded,
          title: 'Último envío',
          value: sharing.lastPosition == null
              ? '-'
              : sharing.lastPosition!.recordedAt.formattedTime,
          color: sharing.failure == null ? AppColors.primary : AppColors.danger,
          softColor: sharing.failure == null
              ? AppColors.primarySoft
              : AppColors.dangerSoft,
        ),
        InfoTile(
          icon: Icons.place_rounded,
          title: 'Ver en el mapa',
          onTap: () => context.push(AppRoutes.map),
        ),
      ],
    );
  }
}
