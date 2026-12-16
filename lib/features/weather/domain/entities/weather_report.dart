import 'package:equatable/equatable.dart';

enum WeatherCondition {
  clear,
  cloudy,
  fog,
  drizzle,
  rain,
  snow,
  storm,
  unknown,
}

/// Clima actual en un punto de la ruta.
class WeatherReport extends Equatable {
  const WeatherReport({
    required this.latitude,
    required this.longitude,
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.observedAt,
    this.apparentTemperatureC,
    this.windGustsKmh,
    this.windDirectionDeg,
    this.condition = WeatherCondition.unknown,
  });

  final double latitude;
  final double longitude;
  final double temperatureC;
  final double? apparentTemperatureC;
  final double windSpeedKmh;
  final double? windGustsKmh;

  /// De dónde viene el viento, en grados (0 = norte).
  final double? windDirectionDeg;
  final WeatherCondition condition;
  final DateTime observedAt;

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    temperatureC,
    apparentTemperatureC,
    windSpeedKmh,
    windGustsKmh,
    windDirectionDeg,
    condition,
    observedAt,
  ];
}
