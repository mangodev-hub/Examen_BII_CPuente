import '../../features/session/domain/entities/app_user.dart';

/// Datos quemados: la app no usa Supabase Auth.
/// Un andinista y un rescatista fijos comparten una sola conversación.
abstract final class DemoData {
  static const AppUser climber = AppUser(
    id: 'andinista-01',
    name: 'Andinista',
    role: UserRole.climber,
  );

  static const AppUser rescuer = AppUser(
    id: 'rescatista-01',
    name: 'Rescatista de guardia',
    role: UserRole.rescuer,
  );

  /// Chat entre los dos roles.
  static const String conversationId = 'cotopaxi-guardia';

  /// Centro del mapa mientras no haya posiciones: cumbre del Cotopaxi.
  static const double fallbackLatitude = -0.6833;
  static const double fallbackLongitude = -78.4372;

  static AppUser userFor(UserRole role) {
    return switch (role) {
      UserRole.climber => climber,
      UserRole.rescuer => rescuer,
    };
  }
}
