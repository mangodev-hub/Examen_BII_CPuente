import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/fall_event.dart';

/// Eventos de caída guardados en el servidor.
/// (La detección vive en `FallDetector`; esto solo los guarda y los reparte.)
abstract interface class FallDetectionRepository {
  /// Andinista: guarda el evento (con posición) y devuelve el guardado.
  Future<Either<Failure, FallEvent>> saveAlert(FallEvent event);

  /// Rescatista: eventos del andinista en tiempo real, el más nuevo primero.
  Stream<Either<Failure, List<FallEvent>>> watchAlerts(String climberId);

  /// Rescatista: "Enterado".
  Future<Either<Failure, Unit>> acknowledge(FallEvent event);
}
