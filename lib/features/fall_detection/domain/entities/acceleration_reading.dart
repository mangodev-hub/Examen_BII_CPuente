import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// De dónde viene la lectura. Toda lectura la lleva, para que la pantalla
/// siempre pueda decir si es real o simulada.
enum SensorSource { real, simulated }

/// Una muestra del acelerómetro, **incluyendo la gravedad**, en m/s².
/// Con el teléfono quieto sobre la mesa la magnitud ronda 9,8 m/s².
class AccelerationReading extends Equatable {
  const AccelerationReading({
    required this.x,
    required this.y,
    required this.z,
    required this.timestamp,
    required this.source,
  });

  final double x;
  final double y;
  final double z;
  final DateTime timestamp;
  final SensorSource source;

  /// Aceleración total |a| = √(x² + y² + z²).
  double get magnitude => math.sqrt(x * x + y * y + z * z);

  @override
  List<Object?> get props => [x, y, z, timestamp, source];
}
