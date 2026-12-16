import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/climber_position.dart';
import '../entities/location_access.dart';

abstract interface class TrackingRepository {
  // ---- Andinista: GPS del teléfono ----

  Future<LocationAccess> checkAccess();

  /// Muestra el diálogo del sistema si todavía se puede.
  Future<LocationAccess> requestAccess();

  /// Abre los ajustes del teléfono (permiso negado para siempre o GPS apagado).
  Future<void> openSettings(LocationAccess access);

  /// Lee el GPS y guarda la posición en el servidor.
  Future<Either<Failure, ClimberPosition>> shareCurrentPosition(
    String climberId,
  );

  /// Última posición guardada desde este teléfono.
  ClimberPosition? get lastSharedPosition;

  // ---- Rescatista: servidor en tiempo real ----

  /// Posiciones recientes, la más nueva primero. Emite de nuevo con cada
  /// posición guardada, sin recargar.
  Stream<Either<Failure, List<ClimberPosition>>> watchTrack(String climberId);

  /// La posición más reciente, o [NotFoundFailure] si aún no hay ninguna.
  Future<Either<Failure, ClimberPosition>> getLatestPosition(String climberId);
}
