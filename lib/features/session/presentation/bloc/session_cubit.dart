import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/usecases/session_usecases.dart';

/// Usuario dentro de la app, o `null` en la pantalla de inicio.
/// `SessionListener` reacciona a los cambios: navega y arranca o detiene
/// el envío de posiciones y la vigilancia de caídas.
class SessionCubit extends Cubit<AppUser?> {
  SessionCubit({required this._enterWithRole, required this._exitSession})
    : super(null);

  final EnterWithRole _enterWithRole;
  final ExitSession _exitSession;

  void enter(UserRole role) => emit(_enterWithRole(role));

  void exit() {
    _exitSession();
    emit(null);
  }
}
