import '../../../../core/constants/demo_data.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/session_repository.dart';

/// Sesión en memoria con los usuarios de [DemoData].
class DemoSessionRepository implements SessionRepository {
  AppUser? _current;

  @override
  AppUser? get currentUser => _current;

  @override
  AppUser enter(UserRole role) => _current = DemoData.userFor(role);

  @override
  void exit() => _current = null;
}
