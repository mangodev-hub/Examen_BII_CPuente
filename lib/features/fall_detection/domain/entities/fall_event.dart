import 'package:equatable/equatable.dart';

import 'acceleration_reading.dart';

/// Ciclo de vida de una posible caída.
enum FallStatus {
  /// El teléfono detectó algo; corre la cuenta regresiva en el andinista.
  awaitingConfirmation,

  /// El andinista tocó "Estoy bien" (p. ej. se le cayó el teléfono).
  dismissedByClimber,

  /// Nadie respondió: se guardó y se avisó al rescatista.
  alertSent,

  /// El rescatista vio la alerta.
  acknowledgedByRescuer,
}

/// Posible caída del andinista.
class FallEvent extends Equatable {
  const FallEvent({
    required this.id,
    required this.climberId,
    required this.detectedAt,
    required this.status,
    required this.source,
    this.latitude,
    this.longitude,
    this.altitude,
  });

  /// Vacío hasta que el servidor lo guarda.
  final String id;
  final String climberId;
  final DateTime detectedAt;
  final FallStatus status;

  /// Si la caída vino del sensor real o del simulador.
  final SensorSource source;
  final double? latitude;
  final double? longitude;
  final double? altitude;

  bool get hasPosition => latitude != null && longitude != null;

  FallEvent copyWith({
    String? id,
    FallStatus? status,
    double? latitude,
    double? longitude,
    double? altitude,
  }) {
    return FallEvent(
      id: id ?? this.id,
      climberId: climberId,
      detectedAt: detectedAt,
      status: status ?? this.status,
      source: source,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      altitude: altitude ?? this.altitude,
    );
  }

  @override
  List<Object?> get props => [
    id,
    climberId,
    detectedAt,
    status,
    source,
    latitude,
    longitude,
    altitude,
  ];
}
