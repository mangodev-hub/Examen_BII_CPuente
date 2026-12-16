import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/acceleration_reading.dart';

/// Única puerta de entrada a las lecturas del acelerómetro.
///
/// El cambio entre sensor real y simulador ocurre **aquí**, no en la pantalla:
/// [watchReadings] es un solo flujo que pasa de una fuente a otra, y cada
/// lectura trae su [SensorSource].
abstract interface class AccelerometerRepository {
  Stream<Either<Failure, AccelerationReading>> watchReadings();

  SensorSource get source;
  Stream<SensorSource> watchSource();
  void setSource(SensorSource source);

  // ---- Controles del simulador ----

  double get simulatedMagnitude;

  /// Fija la lectura del simulador (m/s², gravedad incluida).
  void setSimulatedMagnitude(double magnitude);

  /// Reproduce una caída completa: caída libre y luego golpe.
  void simulateFall();
}
