import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/role_avatar.dart';
import '../../domain/entities/app_user.dart';
import '../bloc/session_cubit.dart';

/// Pantalla de inicio: "Entrar como andinista" / "Entrar como rescatista".
/// La navegación la hace `SessionListener` al cambiar la sesión.
class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final SessionCubit session = context.read<SessionCubit>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Expanded(
            child: Scrollbar(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  MediaQuery.paddingOf(context).top + AppSpacing.xl,
                  AppSpacing.page,
                  AppSpacing.lg,
                ),
                child: Column(
                  children: [
                    const _Illustration(),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      AppConstants.appName,
                      style: text.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'El andinista comparte su posición y el rescatista '
                      'de guardia lo sigue desde el refugio.\n'
                      'Cotopaxi · Chimborazo',
                      style: text.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              BottomPadding.of(context, minimum: AppSpacing.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  onPressed: () => session.enter(UserRole.climber),
                  icon: const RoleAvatar.climber(
                    size: 28,
                    state: RoleAvatarState.entrance,
                  ),
                  label: const Text('Entrar como andinista'),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => session.enter(UserRole.rescuer),
                  icon: const RoleAvatar.rescuer(
                    size: 28,
                    state: RoleAvatarState.entrance,
                  ),
                  label: const Text('Entrar como rescatista'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 220,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircleAvatar(radius: 86, backgroundColor: AppColors.primarySoft),
          Icon(Icons.landscape_rounded, size: 120, color: AppColors.primary),
          Positioned(
            right: 18,
            top: 18,
            child: CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.yellow,
              child: Icon(
                Icons.satellite_alt_rounded,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 14,
            child: CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.my_location_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
