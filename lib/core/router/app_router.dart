import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/fall_detection/presentation/pages/fall_countdown_page.dart';
import '../../features/fall_detection/presentation/pages/fall_monitor_page.dart';
import '../../features/session/domain/entities/app_user.dart';
import '../../features/session/presentation/bloc/session_cubit.dart';
import '../../features/session/presentation/pages/role_selection_page.dart';
import '../../features/tracking/presentation/pages/climber_home_page.dart';
import '../../features/tracking/presentation/pages/rescuer_home_page.dart';
import '../../features/tracking/presentation/pages/tracking_map_page.dart';
import '../di/injection_container.dart';
import 'app_routes.dart';

/// Rutas que solo tienen sentido para un rol.
const Map<String, UserRole> _roleOnly = {
  AppRoutes.climberHome: UserRole.climber,
  AppRoutes.fallMonitor: UserRole.climber,
  AppRoutes.fallCountdown: UserRole.climber,
  AppRoutes.rescuerHome: UserRole.rescuer,
};

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.roleSelection,
  // Sin sesión solo se ve el inicio; cada rol, solo sus pantallas.
  redirect: (_, GoRouterState state) {
    final AppUser? user = sl<SessionCubit>().state;
    final String path = state.matchedLocation;

    if (user == null) {
      return path == AppRoutes.roleSelection ? null : AppRoutes.roleSelection;
    }
    final String home = user.role == UserRole.climber
        ? AppRoutes.climberHome
        : AppRoutes.rescuerHome;
    if (path == AppRoutes.roleSelection) return home;

    final UserRole? only = _roleOnly[path];
    return only != null && only != user.role ? home : null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.roleSelection,
      builder: (_, _) => const RoleSelectionPage(),
    ),
    GoRoute(
      path: AppRoutes.climberHome,
      builder: (_, _) => const ClimberHomePage(),
    ),
    GoRoute(
      path: AppRoutes.rescuerHome,
      builder: (_, _) => const RescuerHomePage(),
    ),
    GoRoute(path: AppRoutes.map, builder: (_, _) => const TrackingMapPage()),
    GoRoute(path: AppRoutes.chat, builder: (_, _) => const ChatPage()),
    GoRoute(
      path: AppRoutes.fallMonitor,
      builder: (_, _) => const FallMonitorPage(),
    ),
    GoRoute(
      path: AppRoutes.fallCountdown,
      pageBuilder: (_, GoRouterState state) => MaterialPage<void>(
        key: state.pageKey,
        fullscreenDialog: true,
        child: const FallCountdownPage(),
      ),
    ),
  ],
);
