/// Animaciones Lottie de los avatares (assets/animations/, 512×512, 30 fps).
///
/// Se usan con el paquete `lottie`, por ejemplo:
/// `Lottie.asset(AppAnimations.climberBreathing)`.
/// Las que dicen "loop" se repiten solas; las de entrada se reproducen una vez
/// (`repeat: false`).
abstract final class AppAnimations {
  static const String _dir = 'assets/animations';

  // Andinista
  /// Reposo (loop, 3 s): respira y solo la cabeza se balancea.
  static const String climberBreathing = '$_dir/andinista_respira.json';

  /// Aparece con un rebote (una vez, 1,5 s).
  static const String climberEntrance = '$_dir/andinista_entrada.json';

  /// Posible caída (loop, 2 s): se sacude con pulsos rojos detrás.
  static const String climberFallAlert = '$_dir/andinista_alerta_caida.json';

  /// La linterna del casco parpadea, se enciende y brilla (loop, 3 s).
  static const String climberHeadlamp = '$_dir/andinista_linterna.json';

  /// Sin conexión (loop, 2,4 s): en gris, semitransparente.
  static const String climberOffline = '$_dir/andinista_sin_conexion.json';

  // Rescatista
  /// Reposo (loop, 3 s): respira y solo la cabeza se balancea.
  static const String rescuerBreathing = '$_dir/rescatista_respira.json';

  /// Aparece con un rebote (una vez, 1,5 s).
  static const String rescuerEntrance = '$_dir/rescatista_entrada.json';

  /// En camino (loop, 2 s): rebota con pulsos verdes detrás.
  static const String rescuerOnTheWay = '$_dir/rescatista_en_camino.json';

  /// Hablando por el micrófono (loop, 1,5 s): ondas azules, para el chat.
  static const String rescuerTalking = '$_dir/rescatista_microfono.json';

  /// Sin conexión (loop, 2,4 s): en gris, semitransparente.
  static const String rescuerOffline = '$_dir/rescatista_sin_conexion.json';
}
