import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/acceleration_reading.dart';
import '../repositories/accelerometer_repository.dart';

/// Flujo de lecturas, venga del sensor real o del simulador.
class WatchAccelerationReadings
    implements StreamUseCase<AccelerationReading, NoParams> {
  const WatchAccelerationReadings(this._repository);

  final AccelerometerRepository _repository;

  @override
  Stream<Either<Failure, AccelerationReading>> call(NoParams params) {
    return _repository.watchReadings();
  }
}

/// Fuente activa ahora y sus cambios (solo para mostrarla).
class WatchSensorSource {
  const WatchSensorSource(this._repository);

  final AccelerometerRepository _repository;

  SensorSource get current => _repository.source;

  Stream<SensorSource> call() => _repository.watchSource();
}

/// Interruptor sensor real ↔ simulador.
class SetSensorSource {
  const SetSensorSource(this._repository);

  final AccelerometerRepository _repository;

  void call(SensorSource source) => _repository.setSource(source);
}

class SetSimulatedMagnitude {
  const SetSimulatedMagnitude(this._repository);

  final AccelerometerRepository _repository;

  void call(double magnitude) => _repository.setSimulatedMagnitude(magnitude);
}

class SimulateFall {
  const SimulateFall(this._repository);

  final AccelerometerRepository _repository;

  void call() => _repository.simulateFall();
}
