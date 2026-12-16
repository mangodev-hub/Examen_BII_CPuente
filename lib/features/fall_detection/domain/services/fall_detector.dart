import '../entities/acceleration_reading.dart';

/// Umbrales del patrón de caída. Gravedad en reposo ≈ 9,8 m/s².
class FallDetectorConfig {
  const FallDetectorConfig({
    this.freeFallThreshold = 3.0,
    this.minFreeFallDuration = const Duration(milliseconds: 100),
    this.impactThreshold = 25.0,
    this.impactWindow = const Duration(milliseconds: 800),
  });

  /// Por debajo de esto el teléfono "casi no registra aceleración": va en el aire.
  final double freeFallThreshold;

  /// Tiempo mínimo en el aire para no confundir con una vibración.
  final Duration minFreeFallDuration;

  /// Golpe fuerte (≈ 2,5 g).
  final double impactThreshold;

  /// El golpe debe llegar dentro de este tiempo tras la caída libre.
  final Duration impactWindow;
}

enum FallPhase {
  /// Lectura normal, sin patrón de caída.
  stable,

  /// El teléfono lleva suficiente tiempo casi sin aceleración.
  freeFall,

  /// Terminó la caída libre; se espera el golpe.
  awaitingImpact,

  /// Caída libre seguida de golpe: posible caída.
  fallDetected,
}

/// Reconoce el patrón "caída libre → golpe fuerte" muestra por muestra.
/// Lógica pura de dominio: no sabe si las lecturas son reales o simuladas.
class FallDetector {
  FallDetector([this.config = const FallDetectorConfig()]);

  final FallDetectorConfig config;

  DateTime? _freeFallStart;
  DateTime? _armedAt;
  FallPhase _phase = FallPhase.stable;

  FallPhase get phase => _phase;

  /// Procesa una lectura y devuelve la fase resultante.
  /// [FallPhase.fallDetected] se devuelve una sola vez por caída.
  FallPhase process(AccelerationReading reading) {
    final double magnitude = reading.magnitude;
    final DateTime t = reading.timestamp;

    // 1. En el aire: casi sin aceleración.
    if (magnitude < config.freeFallThreshold) {
      _freeFallStart ??= t;
      if (t.difference(_freeFallStart!) >= config.minFreeFallDuration) {
        _armedAt = null;
        return _phase = FallPhase.freeFall;
      }
      return _phase;
    }

    // 2. Salió del aire: si estuvo el tiempo suficiente, esperar el golpe.
    if (_freeFallStart != null) {
      if (t.difference(_freeFallStart!) >= config.minFreeFallDuration) {
        _armedAt = t;
      }
      _freeFallStart = null;
    }

    if (_armedAt == null) return _phase = FallPhase.stable;

    // 3. Golpe fuerte a tiempo: posible caída.
    final bool inWindow = t.difference(_armedAt!) <= config.impactWindow;
    if (inWindow && magnitude >= config.impactThreshold) {
      _armedAt = null;
      return _phase = FallPhase.fallDetected;
    }

    if (!inWindow) {
      _armedAt = null;
      return _phase = FallPhase.stable;
    }

    return _phase = FallPhase.awaitingImpact;
  }

  void reset() {
    _freeFallStart = null;
    _armedAt = null;
    _phase = FallPhase.stable;
  }
}
