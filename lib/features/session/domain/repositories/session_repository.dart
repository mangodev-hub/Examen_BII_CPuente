import '../entities/app_user.dart';

/// Sesión local con usuarios quemados: no hay login ni Supabase Auth.
abstract interface class SessionRepository {
  AppUser? get currentUser;

  AppUser enter(UserRole role);

  void exit();
}
