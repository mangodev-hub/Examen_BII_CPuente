import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/router/app_routes.dart';
import '../bloc/fall_monitor_cubit.dart';

/// Abre la cuenta regresiva desde cualquier pantalla en cuanto se detecta
/// una posible caída.
class FallAlertListener extends StatelessWidget {
  const FallAlertListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FallMonitorCubit, FallMonitorState>(
      listenWhen: (FallMonitorState prev, FallMonitorState curr) {
        return prev.status != FallMonitorStatus.countdown &&
            curr.status == FallMonitorStatus.countdown;
      },
      listener: (_, _) => appRouter.push(AppRoutes.fallCountdown),
      child: child,
    );
  }
}
