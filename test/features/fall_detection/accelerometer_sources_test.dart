import 'dart:async';

import 'package:clock/clock.dart';
import 'package:cumbre_segura/core/error/exceptions.dart';
import 'package:cumbre_segura/core/error/failures.dart';
import 'package:cumbre_segura/features/fall_detection/data/datasources/simulated_accelerometer_datasource.dart';
import 'package:cumbre_segura/features/fall_detection/data/repositories/accelerometer_repository_impl.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/acceleration_reading.dart';
import 'package:cumbre_segura/features/fall_detection/domain/services/fall_detector.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fakes.dart';

void main() {
  group('Simulador', () {
    test('En reposo emite ≈ 9,8 m/s² marcado como simulado', () {
      fakeAsync((FakeAsync async) {
        final SimulatedAccelerometerDataSourceImpl sim =
            SimulatedAccelerometerDataSourceImpl(now: clock.now);
        final List<AccelerationReading> readings = [];
        final StreamSubscription<AccelerationReading> sub = sim
            .readings()
            .listen(readings.add);

        async.elapse(const Duration(seconds: 1));
        sub.cancel();

        expect(readings.length, closeTo(50, 1)); // 50 Hz
        expect(
          readings.every((r) => r.source == SensorSource.simulated),
          isTrue,
        );
        expect(readings.last.magnitude, closeTo(9.81, 0.1));
      });
    });

    test('El deslizador cambia la lectura', () {
      fakeAsync((FakeAsync async) {
        final SimulatedAccelerometerDataSourceImpl sim =
            SimulatedAccelerometerDataSourceImpl(now: clock.now);
        final List<AccelerationReading> readings = [];
        final StreamSubscription<AccelerationReading> sub = sim
            .readings()
            .listen(readings.add);

        sim.setMagnitude(20);
        async.elapse(const Duration(milliseconds: 100));
        sub.cancel();

        expect(readings.last.magnitude, closeTo(20, 0.1));
      });
    });

    test('"Simular caída" produce el evento completo en el detector', () {
      fakeAsync((FakeAsync async) {
        final SimulatedAccelerometerDataSourceImpl sim =
            SimulatedAccelerometerDataSourceImpl(now: clock.now);
        final FallDetector detector = FallDetector();
        final List<FallPhase> phases = [];
        final StreamSubscription<AccelerationReading> sub = sim
            .readings()
            .listen((AccelerationReading r) => phases.add(detector.process(r)));

        async.elapse(const Duration(milliseconds: 200));
        expect(phases, isNot(contains(FallPhase.fallDetected)));

        sim.simulateFall();
        async.elapse(const Duration(seconds: 1));
        sub.cancel();

        expect(phases, contains(FallPhase.freeFall));
        expect(phases.where((p) => p == FallPhase.fallDetected), hasLength(1));
      });
    });
  });

  group('Repositorio: interruptor real ↔ simulado', () {
    test('Un solo flujo que cambia de fuente sin reconectarse', () {
      fakeAsync((FakeAsync async) {
        final FakeRealDataSource real = FakeRealDataSource();
        final AccelerometerRepositoryImpl repo = AccelerometerRepositoryImpl(
          real: real,
          simulated: SimulatedAccelerometerDataSourceImpl(now: clock.now),
        );
        final List<AccelerationReading> readings = [];
        final StreamSubscription<Either<Failure, AccelerationReading>> sub =
            repo.watchReadings().listen((e) => e.map(readings.add));

        real.emit(9.8);
        async.flushMicrotasks();
        expect(readings.single.source, SensorSource.real);

        repo.setSource(SensorSource.simulated);
        async.elapse(const Duration(milliseconds: 100));
        real.emit(9.8); // ya no debe llegar
        async.flushMicrotasks();
        expect(readings.skip(1), isNotEmpty);
        expect(
          readings.skip(1).every((r) => r.source == SensorSource.simulated),
          isTrue,
        );

        final int count = readings.length;
        repo.setSource(SensorSource.real);
        async.elapse(const Duration(milliseconds: 100)); // simulador apagado
        expect(readings.length, count);
        real.emit(9.8);
        async.flushMicrotasks();
        expect(readings.last.source, SensorSource.real);

        sub.cancel();
      });
    });

    test('Sensor real sin acelerómetro se reporta como SensorFailure', () {
      fakeAsync((FakeAsync async) {
        final FakeRealDataSource real = FakeRealDataSource();
        final AccelerometerRepositoryImpl repo = AccelerometerRepositoryImpl(
          real: real,
          simulated: SimulatedAccelerometerDataSourceImpl(now: clock.now),
        );
        final List<Failure> failures = [];
        final StreamSubscription<Either<Failure, AccelerationReading>> sub =
            repo.watchReadings().listen((e) => e.mapLeft(failures.add));

        real.controller.addError(const SensorException('sin sensor'));
        async.flushMicrotasks();
        sub.cancel();

        expect(failures.single, isA<SensorFailure>());
      });
    });
  });
}
