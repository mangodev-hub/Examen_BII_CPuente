import '../../domain/entities/weather_report.dart';

/// Respuesta de Open-Meteo (`/v1/forecast?current=...`).
abstract final class WeatherReportModel {
  static WeatherReport fromOpenMeteo(Map<String, dynamic> json) {
    final Map<String, dynamic> current =
        json['current'] as Map<String, dynamic>;

    double? number(String key) => (current[key] as num?)?.toDouble();

    return WeatherReport(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      temperatureC: number('temperature_2m')!,
      apparentTemperatureC: number('apparent_temperature'),
      windSpeedKmh: number('wind_speed_10m')!,
      windGustsKmh: number('wind_gusts_10m'),
      windDirectionDeg: number('wind_direction_10m'),
      condition: conditionFromWmo(current['weather_code'] as int?),
      observedAt: DateTime.now(),
    );
  }

  /// Códigos WMO que usa Open-Meteo.
  static WeatherCondition conditionFromWmo(int? code) {
    return switch (code) {
      null => WeatherCondition.unknown,
      0 || 1 => WeatherCondition.clear,
      2 || 3 => WeatherCondition.cloudy,
      45 || 48 => WeatherCondition.fog,
      >= 51 && <= 57 => WeatherCondition.drizzle,
      >= 61 && <= 67 || >= 80 && <= 82 => WeatherCondition.rain,
      >= 71 && <= 77 || 85 || 86 => WeatherCondition.snow,
      >= 95 && <= 99 => WeatherCondition.storm,
      _ => WeatherCondition.unknown,
    };
  }
}
