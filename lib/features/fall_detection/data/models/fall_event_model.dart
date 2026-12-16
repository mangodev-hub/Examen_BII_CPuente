import '../../domain/entities/acceleration_reading.dart';
import '../../domain/entities/fall_event.dart';

/// Fila de la tabla `fall_events`.
abstract final class FallEventModel {
  static FallEvent fromJson(Map<String, dynamic> json) {
    return FallEvent(
      id: json['id'] as String,
      climberId: json['climber_id'] as String,
      detectedAt: DateTime.parse(json['detected_at'] as String).toLocal(),
      status: switch (json['status'] as String) {
        'acknowledged' => FallStatus.acknowledgedByRescuer,
        _ => FallStatus.alertSent,
      },
      source: switch (json['source'] as String) {
        'simulated' => SensorSource.simulated,
        _ => SensorSource.real,
      },
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      altitude: (json['altitude'] as num?)?.toDouble(),
    );
  }

  static Map<String, dynamic> toInsertJson(FallEvent event) {
    return {
      'climber_id': event.climberId,
      'detected_at': event.detectedAt.toUtc().toIso8601String(),
      'status': 'alert_sent',
      'source': event.source == SensorSource.simulated ? 'simulated' : 'real',
      'latitude': event.latitude,
      'longitude': event.longitude,
      'altitude': event.altitude,
    };
  }
}
