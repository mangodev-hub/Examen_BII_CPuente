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
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints viewport) {
                return Scrollbar(
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      // Centra el contenido en el alto disponible y, si no
                      // cabe (pantalla baja o texto grande), deja desplazar.
                      constraints: BoxConstraints(
                        minHeight: viewport.maxHeight,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          MediaQuery.paddingOf(context).top + AppSpacing.lg,
                          AppSpacing.page,
                          AppSpacing.lg,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const _RolesHero(),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              AppConstants.appName,
                              style: text.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'El andinista comparte su posición y el '
                              'rescatista de guardia lo sigue desde el '
                              'refugio.\nCotopaxi · Chimborazo',
                              style: text.bodyMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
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
                  icon: const Icon(Icons.hiking_rounded),
                  label: const Text('Entrar como andinista'),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: () => session.enter(UserRole.rescuer),
                  icon: const Icon(Icons.health_and_safety_rounded),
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

/// Los dos personajes, grandes y lado a lado, con su rol debajo.
class _RolesHero extends StatelessWidget {
  const _RolesHero();

  static const double _maxAvatar = 180;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = ((constraints.maxWidth - AppSpacing.md) / 2)
            .clamp(0, _maxAvatar)
            .toDouble();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoleFigure(
              label: 'Andinista',
              avatar: RoleAvatar.climber(
                size: size,
                state: RoleAvatarState.entrance,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            _RoleFigure(
              label: 'Rescatista',
              avatar: RoleAvatar.rescuer(
                size: size,
                state: RoleAvatarState.entrance,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RoleFigure extends StatelessWidget {
  const _RoleFigure({required this.label, required this.avatar});

  final String label;
  final Widget avatar;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        const SizedBox(height: AppSpacing.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
