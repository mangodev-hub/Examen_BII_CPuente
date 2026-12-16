import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/demo_data.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/app_routes.dart';
import '../../../fall_detection/presentation/bloc/fall_alerts_cubit.dart';
import '../../../fall_detection/presentation/bloc/fall_monitor_cubit.dart';
import '../../../tracking/presentation/bloc/climber_track_cubit.dart';
import '../../../tracking/presentation/bloc/location_sharing_cubit.dart';
import '../../domain/entities/app_user.dart';
import '../bloc/session_cubit.dart';

/// Un solo lugar que reacciona a entrar y salir:
/// - Andinista: empieza a enviar posiciones y a vigilar caídas.
/// - Rescatista: escucha posiciones y alertas en tiempo real.
/// - Salir: detiene todo (deja de enviar posiciones) y vuelve al inicio.
class SessionListener extends StatelessWidget {
  const SessionListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionCubit, AppUser?>(
      listener: (BuildContext context, AppUser? user) {
        final LocationSharingCubit sharing = context
            .read<LocationSharingCubit>();
        final FallMonitorCubit monitor = context.read<FallMonitorCubit>();
        final ClimberTrackCubit track = context.read<ClimberTrackCubit>();
        final FallAlertsCubit alerts = context.read<FallAlertsCubit>();

        if (user == null) {
          sharing.stop();
          monitor.stop();
          track.stop();
          alerts.stop();
          appRouter.go(AppRoutes.roleSelection);
          return;
        }

        // El mapa sigue al andinista en ambos roles.
        track.start(DemoData.climber.id);

        switch (user.role) {
          case UserRole.climber:
            sharing.start(user.id);
            monitor.start(climberId: user.id);
            appRouter.go(AppRoutes.climberHome);
          case UserRole.rescuer:
            alerts.start(DemoData.climber.id);
            appRouter.go(AppRoutes.rescuerHome);
        }
      },
      child: child,
    );
  }
}
