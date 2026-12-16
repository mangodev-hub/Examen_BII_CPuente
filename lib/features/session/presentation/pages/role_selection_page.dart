import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_animations.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/role_avatar.dart';
import '../../domain/entities/app_user.dart';
import '../bloc/session_cubit.dart';

/// Pantalla de inicio: cada personaje con su botón "Entrar" debajo.
/// La navegación la hace `SessionListener` al cambiar la sesión.
class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints viewport) {
          // Las montañas crecen con el alto de la pantalla para que los
          // botones se vean sin desplazar; en pantallas bajas se ocultan.
          final double mountains = (viewport.maxHeight * 0.18).clamp(0, 180);
          final bool showMountains = mountains >= _Mountains.minHeight;

          return Scrollbar(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                // Centra el contenido en el alto disponible y, si no cabe
                // (pantalla baja o texto grande), deja desplazar.
                constraints: BoxConstraints(minHeight: viewport.maxHeight),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    MediaQuery.paddingOf(context).top + AppSpacing.lg,
                    AppSpacing.page,
                    BottomPadding.of(context, minimum: AppSpacing.lg),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (showMountains) ...[
                        _Mountains(height: mountains),
                        const SizedBox(height: AppSpacing.md),
                      ],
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
                      const SizedBox(height: AppSpacing.xl),
                      const _RoleChoices(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Cotopaxi y Chimborazo con el mismo trazo que los personajes. La entrada
/// (las líneas se dibujan) se ve una vez y después solo se repite el bucle.
class _Mountains extends StatefulWidget {
  const _Mountains({required this.height});

  /// Por debajo de este alto el dibujo ya no se distingue y no se muestra.
  static const double minHeight = 90;

  final double height;

  @override
  State<_Mountains> createState() => _MountainsState();
}

class _MountainsState extends State<_Mountains>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  void _start(LottieComposition composition) {
    _controller.duration = composition.duration;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Sin movimiento: el dibujo completo, quieto.
      _controller.value = 1;
      return;
    }
    const double loopFrom = AppAnimations.startMountainsLoopFrom;
    _controller.forward(from: 0).then((_) {
      if (!mounted) return;
      _controller.repeat(
        min: loopFrom,
        max: 1,
        period: composition.duration * (1 - loopFrom),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        child: AspectRatio(
          aspectRatio: 2,
          child: Lottie.asset(
            AppAnimations.startMountains,
            controller: _controller,
            onLoaded: _start,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

/// Los dos personajes, grandes y lado a lado, cada uno con su botón.
class _RoleChoices extends StatelessWidget {
  const _RoleChoices();

  static const double _maxAvatar = 180;

  @override
  Widget build(BuildContext context) {
    final SessionCubit session = context.read<SessionCubit>();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double size = ((constraints.maxWidth - AppSpacing.md) / 2)
            .clamp(0, _maxAvatar)
            .toDouble();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoleChoice(
              size: size,
              name: 'Andinista',
              semanticLabel: 'Entrar como andinista',
              primary: true,
              avatar: RoleAvatar.climber(
                size: size,
                state: RoleAvatarState.entrance,
              ),
              onEnter: () => session.enter(UserRole.climber),
            ),
            const SizedBox(width: AppSpacing.md),
            _RoleChoice(
              size: size,
              name: 'Rescatista',
              semanticLabel: 'Entrar como rescatista',
              primary: false,
              avatar: RoleAvatar.rescuer(
                size: size,
                state: RoleAvatarState.entrance,
              ),
              onEnter: () => session.enter(UserRole.rescuer),
            ),
          ],
        );
      },
    );
  }
}

class _RoleChoice extends StatelessWidget {
  const _RoleChoice({
    required this.size,
    required this.name,
    required this.semanticLabel,
    required this.primary,
    required this.avatar,
    required this.onEnter,
  });

  final double size;
  final String name;

  /// Lo que oye el lector de pantalla: dos botones "Entrar" iguales no
  /// dirían a qué rol entra cada uno.
  final String semanticLabel;

  /// El andinista va con botón relleno; el rescatista, con contorno.
  final bool primary;
  final Widget avatar;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final Widget label = Text('Entrar', semanticsLabel: semanticLabel);

    return SizedBox(
      width: size,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Tocar el personaje también entra; el botón ya lo anuncia.
          ExcludeSemantics(
            child: GestureDetector(onTap: onEnter, child: avatar),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            name,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: primary
                ? FilledButton(onPressed: onEnter, child: label)
                : OutlinedButton(onPressed: onEnter, child: label),
          ),
        ],
      ),
    );
  }
}
