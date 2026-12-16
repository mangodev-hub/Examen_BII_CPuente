import 'dart:async';

import 'package:fpdart/fpdart.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/acceleration_reading.dart';
import '../../domain/repositories/accelerometer_repository.dart';
import '../datasources/real_accelerometer_datasource.dart';
import '../datasources/simulated_accelerometer_datasource.dart';

/// Aquí vive el interruptor real ↔ simulado. Quien escucha [watchReadings]
/// recibe un solo flujo; al cambiar la fuente, el flujo se reconecta solo.
class AccelerometerRepositoryImpl implements AccelerometerRepository {
  AccelerometerRepositoryImpl({
    required this._real,
    required this._simulated,
    SensorSource initialSource = SensorSource.real,
  }) : _source = initialSource;

  final RealAccelerometerDataSource _real;
  final SimulatedAccelerometerDataSource _simulated;
  final StreamController<SensorSource> _sourceChanges =
      StreamController<SensorSource>.broadcast();

  SensorSource _source;

  @override
  SensorSource get source => _source;

  @override
  Stream<SensorSource> watchSource() => _sourceChanges.stream;

  @override
  void setSource(SensorSource source) {
    if (source == _source) return;
    _source = source;
    _sourceChanges.add(source);
  }

  @override
  Stream<Either<Failure, AccelerationReading>> watchReadings() {
    late final StreamController<Either<Failure, AccelerationReading>> output;
    StreamSubscription<AccelerationReading>? readingSub;
    StreamSubscription<SensorSource>? sourceSub;

    void connect(SensorSource source) {
      final StreamSubscription<AccelerationReading>? previous = readingSub;
      final Stream<AccelerationReading> stream = switch (source) {
        SensorSource.real => _real.readings(),
        SensorSource.simulated => _simulated.readings(),
      };
      readingSub = stream.listen(
        (AccelerationReading r) => output.add(Right(r)),
        onError: (Object e) => output.add(Left(_toFailure(e))),
      );
      previous?.cancel();
    }

    output = StreamController<Either<Failure, AccelerationReading>>(
      onListen: () {
        connect(_source);
        sourceSub = _sourceChanges.stream.listen(connect);
      },
      onCancel: () {
        sourceSub?.cancel();
        readingSub?.cancel();
      },
    );

    return output.stream;
  }

  Failure _toFailure(Object error) {
    if (error is SensorException) {
      return SensorFailure(error.message ?? 'Acelerómetro no disponible');
    }
    return const SensorFailure('Acelerómetro no disponible');
  }

  // ---- Simulador ----

  @override
  double get simulatedMagnitude => _simulated.magnitude;

  @override
  void setSimulatedMagnitude(double magnitude) {
    _simulated.setMagnitude(magnitude);
  }

  @override
  void simulateFall() => _simulated.simulateFall();
}
