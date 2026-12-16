import '../../domain/entities/climber_position.dart';

/// Fila de la tabla `positions`.
abstract final class ClimberPositionModel {
  static ClimberPosition fromJson(Map<String, dynamic> json) {
    return ClimberPosition(
      climberId: json['climber_id'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      altitude: (json['altitude'] as num?)?.toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      recordedAt: DateTime.parse(json['recorded_at'] as String).toLocal(),
    );
  }

  static Map<String, dynamic> toJson(ClimberPosition position) {
    return {
      'climber_id': position.climberId,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'altitude': position.altitude,
      'accuracy': position.accuracy,
      'recorded_at': position.recordedAt.toUtc().toIso8601String(),
    };
  }
}
