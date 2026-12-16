import 'package:sensors_plus/sensors_plus.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/acceleration_reading.dart';

abstract interface class RealAccelerometerDataSource {
  Stream<AccelerationReading> readings();
}

/// Acelerómetro del teléfono **con gravedad** (`accelerometerEventStream`,
/// no `userAccelerometerEventStream`, que la resta).
class SensorsPlusAccelerometerDataSource
    implements RealAccelerometerDataSource {
  const SensorsPlusAccelerometerDataSource();

  /// 20 ms ≈ 50 lecturas por segundo: suficiente para ver la caída libre,
  /// que dura unas décimas de segundo.
  static const Duration samplingPeriod = SensorInterval.gameInterval;

  @override
  Stream<AccelerationReading> readings() {
    return accelerometerEventStream(samplingPeriod: samplingPeriod)
        .map(
          (AccelerometerEvent e) => AccelerationReading(
            x: e.x,
            y: e.y,
            z: e.z,
            // Reloj de pared en ambas fuentes, para que el detector compare
            // tiempos sin importar de dónde venga la lectura.
            timestamp: DateTime.now(),
            source: SensorSource.real,
          ),
        )
        .handleError((Object error) {
          throw SensorException('Acelerómetro no disponible: $error');
        });
  }
}
