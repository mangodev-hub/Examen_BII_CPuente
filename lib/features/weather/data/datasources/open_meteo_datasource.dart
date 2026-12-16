import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/weather_report.dart';
import '../models/weather_report_model.dart';

abstract interface class WeatherRemoteDataSource {
  Future<WeatherReport> currentAt(double latitude, double longitude);
}

/// Open-Meteo: gratis y sin clave de API.
class OpenMeteoDataSource implements WeatherRemoteDataSource {
  const OpenMeteoDataSource(this._client);

  final http.Client _client;

  static const Duration timeout = Duration(seconds: 10);

  @override
  Future<WeatherReport> currentAt(double latitude, double longitude) async {
    final Uri uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$latitude',
      'longitude': '$longitude',
      'current': [
        'temperature_2m',
        'apparent_temperature',
        'wind_speed_10m',
        'wind_gusts_10m',
        'wind_direction_10m',
        'weather_code',
      ].join(','),
      'wind_speed_unit': 'kmh',
      'timezone': 'auto',
    });

    final http.Response response = await _client.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw ServerException('Open-Meteo respondió ${response.statusCode}');
    }

    try {
      return WeatherReportModel.fromOpenMeteo(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } on Object catch (e) {
      throw ServerException('Respuesta de clima inválida: $e');
    }
  }
}
