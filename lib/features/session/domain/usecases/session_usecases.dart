import '../entities/app_user.dart';
import '../repositories/session_repository.dart';

/// "Entrar como andinista" / "Entrar como rescatista".
class EnterWithRole {
  const EnterWithRole(this._repository);

  final SessionRepository _repository;

  AppUser call(UserRole role) => _repository.enter(role);
}

/// "Salir": vuelve a la pantalla de inicio.
class ExitSession {
  const ExitSession(this._repository);

  final SessionRepository _repository;

  void call() => _repository.exit();
}
