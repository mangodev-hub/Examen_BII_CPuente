import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import '../../domain/entities/acceleration_reading.dart';

abstract interface class SimulatedAccelerometerDataSource {
  Stream<AccelerationReading> readings();

  double get magnitude;
  void setMagnitude(double magnitude);

  /// Encola la secuencia completa de una caída.
  void simulateFall();
}

/// Simulador del acelerómetro para validar sin dejar caer el teléfono.
/// Emite al mismo ritmo que el sensor real (cada 20 ms) mientras alguien
/// escucha.
class SimulatedAccelerometerDataSourceImpl
    implements SimulatedAccelerometerDataSource {
  SimulatedAccelerometerDataSourceImpl({
    DateTime Function()? now,
    math.Random? random,
  }) : _now = now ?? DateTime.now,
       _random = random ?? math.Random();

  static const double gravity = 9.81;
  static const double minMagnitude = 0;
  static const double maxMagnitude = 40;
  static const Duration tick = Duration(milliseconds: 20);

  /// Caída completa, una lectura por tick:
  /// 400 ms en el aire → golpe → quieto en el suelo.
  static final List<double> fallSequence = [
    for (int i = 0; i < 20; i++) 0.6, // caída libre
    34, 28, 19, // golpe
    for (int i = 0; i < 10; i++) gravity, // en el suelo
  ];

  final DateTime Function() _now;
  final math.Random _random;
  final Queue<double> _script = Queue<double>();

  double _magnitude = gravity;
  Timer? _timer;

  late final StreamController<AccelerationReading> _controller =
      StreamController<AccelerationReading>.broadcast(
        onListen: _start,
        onCancel: _stop,
      );

  @override
  Stream<AccelerationReading> readings() => _controller.stream;

  @override
  double get magnitude => _magnitude;

  @override
  void setMagnitude(double magnitude) {
    _magnitude = magnitude.clamp(minMagnitude, maxMagnitude).toDouble();
  }

  @override
  void simulateFall() {
    _script
      ..clear()
      ..addAll(fallSequence);
  }

  void _start() {
    _timer ??= Timer.periodic(tick, (_) => _emit());
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _emit() {
    final double value = _script.isNotEmpty
        ? _script.removeFirst()
        : _magnitude;

    // Un poco de ruido para que se vea como un sensor vivo.
    final double x = _noise();
    final double y = _noise();
    final double z = math.sqrt(math.max(0, value * value - x * x - y * y));

    _controller.add(
      AccelerationReading(
        x: x,
        y: y,
        z: z,
        timestamp: _now(),
        source: SensorSource.simulated,
      ),
    );
  }

  double _noise() => (_random.nextDouble() - 0.5) * 0.08;
}
