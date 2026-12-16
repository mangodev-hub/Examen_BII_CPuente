import 'package:cumbre_segura/features/fall_detection/domain/entities/acceleration_reading.dart';
import 'package:cumbre_segura/features/fall_detection/domain/services/fall_detector.dart';
import 'package:flutter_test/flutter_test.dart';

/// Alimenta el detector con magnitudes, una cada 20 ms (como el sensor).
List<FallPhase> feed(FallDetector detector, List<double> magnitudes) {
  final DateTime start = DateTime(2026);
  return [
    for (int i = 0; i < magnitudes.length; i++)
      detector.process(
        AccelerationReading(
          x: 0,
          y: 0,
          z: magnitudes[i],
          timestamp: start.add(Duration(milliseconds: 20 * i)),
          source: SensorSource.simulated,
        ),
      ),
  ];
}

List<double> repeat(double v, int n) => List<double>.filled(n, v);

void main() {
  late FallDetector detector;

  setUp(() => detector = FallDetector());

  test('Teléfono quieto (≈ 9,8 m/s²) no es caída', () {
    final List<FallPhase> phases = feed(detector, repeat(9.81, 100));
    expect(phases, everyElement(FallPhase.stable));
  });

  test('En el aire y luego golpe fuerte es posible caída', () {
    final List<FallPhase> phases = feed(detector, [
      ...repeat(9.81, 5),
      ...repeat(0.5, 20), // 400 ms en el aire
      34, // golpe
      ...repeat(9.81, 5),
    ]);
    expect(phases.where((p) => p == FallPhase.fallDetected), hasLength(1));
    expect(phases, contains(FallPhase.freeFall));
  });

  test('Golpe sin caída libre previa no es caída (p. ej. un pisotón)', () {
    final List<FallPhase> phases = feed(detector, [
      ...repeat(9.81, 5),
      34,
      ...repeat(9.81, 5),
    ]);
    expect(phases, isNot(contains(FallPhase.fallDetected)));
  });

  test('Caída libre muy corta (vibración) no cuenta', () {
    final List<FallPhase> phases = feed(detector, [
      ...repeat(9.81, 5),
      ...repeat(0.5, 3), // 60 ms < 100 ms
      34,
    ]);
    expect(phases, isNot(contains(FallPhase.fallDetected)));
  });

  test('Caída libre sin golpe a tiempo no es caída', () {
    final List<FallPhase> phases = feed(detector, [
      ...repeat(0.5, 20),
      ...repeat(9.81, 50), // 1 s tranquilo
      34, // golpe tardío
    ]);
    expect(phases, isNot(contains(FallPhase.fallDetected)));
  });

  test('Tras detectar, otra caída completa vuelve a detectarse', () {
    final List<double> fall = [...repeat(0.5, 20), 34, ...repeat(9.81, 5)];
    final List<FallPhase> phases = feed(detector, [...fall, ...fall]);
    expect(phases.where((p) => p == FallPhase.fallDetected), hasLength(2));
  });
}
