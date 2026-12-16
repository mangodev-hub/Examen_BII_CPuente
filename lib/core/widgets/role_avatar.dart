import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_animations.dart';
import '../theme/app_colors.dart';

/// Qué está pasando con la persona del avatar. Cada rol tiene su propia
/// animación; si un rol no tiene la del estado pedido, se usa [idle].
enum RoleAvatarState {
  /// Reposo: respira y balancea la cabeza.
  idle,

  /// Aparece con un rebote una vez y luego queda en [idle].
  entrance,

  /// Solo andinista: posible caída (se sacude, pulsos rojos).
  fallAlert,

  /// Solo andinista: linterna del casco encendida (de noche).
  headlamp,

  /// Solo rescatista: va en camino (rebota, pulsos verdes).
  onTheWay,

  /// Solo rescatista: habla por el micrófono (chat).
  talking,

  /// Sin conexión: en gris y semitransparente.
  offline,
}

/// Avatar ilustrado y animado de cada rol, recortado en círculo sobre fondo
/// blanco para que se lea igual sobre el encabezado azul y sobre fondos
/// claros. Es decorativo: siempre va junto al nombre del rol en texto.
///
/// Mientras carga la animación (o si falla) muestra el SVG estático. Si el
/// teléfono pide reducir movimiento, o [animate] es `false`, queda quieto en
/// el primer cuadro.
class RoleAvatar extends StatefulWidget {
  const RoleAvatar.climber({
    super.key,
    this.size = 40,
    this.state = RoleAvatarState.idle,
    this.animate = true,
  }) : _climber = true;

  const RoleAvatar.rescuer({
    super.key,
    this.size = 40,
    this.state = RoleAvatarState.idle,
    this.animate = true,
  }) : _climber = false;

  final double size;
  final RoleAvatarState state;

  /// `false` para avatares repetidos (p. ej. en cada mensaje del chat):
  /// se dibujan quietos y no gastan batería.
  final bool animate;

  final bool _climber;

  @override
  State<RoleAvatar> createState() => _RoleAvatarState();
}

class _RoleAvatarState extends State<RoleAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(vsync: this)
    ..addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _entranceDone = true);
      }
    });

  bool _entranceDone = false;

  @override
  void didUpdateWidget(RoleAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state == RoleAvatarState.entrance &&
        oldWidget.state != RoleAvatarState.entrance) {
      _entranceDone = false;
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  String get _svg => widget._climber
      ? 'assets/images/andinista.svg'
      : 'assets/images/rescatista.svg';

  /// Estado real a mostrar: la entrada termina en reposo, y lo que el rol
  /// no tiene cae en reposo.
  RoleAvatarState _effectiveState(bool moving) {
    final RoleAvatarState s = widget.state;
    if (s == RoleAvatarState.entrance && (!moving || _entranceDone)) {
      return RoleAvatarState.idle;
    }
    final bool supported = switch (s) {
      RoleAvatarState.fallAlert || RoleAvatarState.headlamp => widget._climber,
      RoleAvatarState.onTheWay || RoleAvatarState.talking => !widget._climber,
      _ => true,
    };
    return supported ? s : RoleAvatarState.idle;
  }

  String _asset(RoleAvatarState s) => widget._climber
      ? switch (s) {
          RoleAvatarState.entrance => AppAnimations.climberEntrance,
          RoleAvatarState.fallAlert => AppAnimations.climberFallAlert,
          RoleAvatarState.headlamp => AppAnimations.climberHeadlamp,
          RoleAvatarState.offline => AppAnimations.climberOffline,
          _ => AppAnimations.climberBreathing,
        }
      : switch (s) {
          RoleAvatarState.entrance => AppAnimations.rescuerEntrance,
          RoleAvatarState.onTheWay => AppAnimations.rescuerOnTheWay,
          RoleAvatarState.talking => AppAnimations.rescuerTalking,
          RoleAvatarState.offline => AppAnimations.rescuerOffline,
          _ => AppAnimations.rescuerBreathing,
        };

  @override
  Widget build(BuildContext context) {
    final bool moving =
        widget.animate && !MediaQuery.disableAnimationsOf(context);
    final RoleAvatarState state = _effectiveState(moving);
    final bool once = state == RoleAvatarState.entrance;

    // Mismo encuadre que el SVG: el dibujo llega hasta el borde inferior del
    // lienzo, así que se alinea abajo para que los hombros toquen el círculo.
    final Widget placeholder = Opacity(
      opacity: state == RoleAvatarState.offline ? 0.45 : 1,
      child: SvgPicture.asset(
        _svg,
        fit: BoxFit.cover,
        alignment: Alignment.bottomCenter,
      ),
    );

    return ExcludeSemantics(
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(color: AppColors.primarySoft),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Lottie.asset(
          _asset(state),
          // La clave obliga a recargar al cambiar de estado.
          key: ValueKey<RoleAvatarState>(state),
          controller: once ? _entrance : null,
          animate: moving,
          repeat: !once,
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
          onLoaded: once
              ? (LottieComposition composition) => _entrance
                  ..duration = composition.duration
                  ..forward(from: 0)
              : null,
          frameBuilder: (
            BuildContext context,
            Widget child,
            LottieComposition? c,
          ) => c == null ? placeholder : child,
          errorBuilder: (BuildContext context, Object error, StackTrace? st) =>
              placeholder,
        ),
      ),
    );
  }
}
