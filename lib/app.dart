import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/fall_detection/presentation/bloc/fall_alerts_cubit.dart';
import 'features/fall_detection/presentation/bloc/fall_monitor_cubit.dart';
import 'features/fall_detection/presentation/bloc/sensor_simulator_cubit.dart';
import 'features/fall_detection/presentation/widgets/fall_alert_listener.dart';
import 'features/session/presentation/bloc/session_cubit.dart';
import 'features/session/presentation/widgets/session_listener.dart';
import 'features/tracking/presentation/bloc/climber_track_cubit.dart';
import 'features/tracking/presentation/bloc/location_sharing_cubit.dart';

class CumbreSeguraApp extends StatelessWidget {
  const CumbreSeguraApp({super.key});

  @override
  Widget build(BuildContext context) {
    // `.value`: los cubits son singletons del service locator y viven
    // más que cualquier pantalla.
    return MultiBlocProvider(
      providers: [
        BlocProvider<SessionCubit>.value(value: sl()),
        BlocProvider<LocationSharingCubit>.value(value: sl()),
        BlocProvider<ClimberTrackCubit>.value(value: sl()),
        BlocProvider<FallMonitorCubit>.value(value: sl()),
        BlocProvider<SensorSimulatorCubit>.value(value: sl()),
        BlocProvider<FallAlertsCubit>.value(value: sl()),
      ],
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: appRouter,
        builder: (_, Widget? child) {
          return SessionListener(
            child: FallAlertListener(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}
