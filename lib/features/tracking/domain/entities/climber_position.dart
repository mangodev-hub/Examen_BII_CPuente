import 'package:equatable/equatable.dart';

/// Una posición del andinista guardada en el servidor.
class ClimberPosition extends Equatable {
  const ClimberPosition({
    required this.climberId,
    required this.latitude,
    required this.longitude,
    required this.recordedAt,
    this.altitude,
    this.accuracy,
  });

  final String climberId;
  final double latitude;
  final double longitude;

  /// Metros sobre el nivel del mar.
  final double? altitude;

  /// Precisión horizontal del GPS en metros.
  final double? accuracy;

  final DateTime recordedAt;

  @override
  List<Object?> get props => [
    climberId,
    latitude,
    longitude,
    altitude,
    accuracy,
    recordedAt,
  ];
}
