import 'package:cumbre_segura/core/error/failures.dart';
import 'package:cumbre_segura/features/tracking/domain/entities/climber_position.dart';
import 'package:cumbre_segura/features/weather/data/models/weather_report_model.dart';
import 'package:cumbre_segura/features/weather/domain/entities/weather_report.dart';
import 'package:cumbre_segura/features/weather/domain/usecases/get_weather_at_climber.dart';
import 'package:cumbre_segura/features/weather/presentation/bloc/weather_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  group('Open-Meteo', () {
    test('Lee temperatura, viento y condición de "current"', () {
      final WeatherReport r = WeatherReportModel.fromOpenMeteo({
        'latitude': -0.68,
        'longitude': -78.44,
        'current': {
          'temperature_2m': -6.3,
          'apparent_temperature': -13.1,
          'wind_speed_10m': 38,
          'wind_gusts_10m': 61.2,
          'wind_direction_10m': 250,
          'weather_code': 73,
        },
      });

      expect(r.temperatureC, -6.3);
      expect(r.apparentTemperatureC, -13.1);
      expect(r.windSpeedKmh, 38);
      expect(r.windGustsKmh, 61.2);
      expect(r.windDirectionDeg, 250);
      expect(r.condition, WeatherCondition.snow);
    });

    test('Códigos WMO', () {
      expect(WeatherReportModel.conditionFromWmo(0), WeatherCondition.clear);
      expect(WeatherReportModel.conditionFromWmo(45), WeatherCondition.fog);
      expect(WeatherReportModel.conditionFromWmo(81), WeatherCondition.rain);
      expect(WeatherReportModel.conditionFromWmo(96), WeatherCondition.storm);
      expect(
        WeatherReportModel.conditionFromWmo(null),
        WeatherCondition.unknown,
      );
    });
  });

  group('Clima en la posición del andinista', () {
    late FakeTrackingRepository tracking;
    late FakeWeatherRepository weather;
    late WeatherCubit cubit;

    setUp(() {
      tracking = FakeTrackingRepository();
      weather = FakeWeatherRepository();
      cubit = WeatherCubit(
        getWeather: GetWeatherAtClimber(tracking: tracking, weather: weather),
        climberId: 'andinista-01',
      );
    });

    tearDown(() => cubit.close());

    test('Sin posición: no consulta la API y lo indica', () async {
      await cubit.load();
      expect(cubit.state.status, WeatherStatus.noPosition);
      expect(weather.calls, 0);
    });

    test('Con posición: consulta el clima en ese punto', () async {
      tracking.addRemote(
        ClimberPosition(
          climberId: 'andinista-01',
          latitude: -1.4693,
          longitude: -78.8169,
          altitude: 5300,
          recordedAt: DateTime(2026, 12, 16, 10),
        ),
      );

      await cubit.load();

      expect(cubit.state.status, WeatherStatus.loaded);
      expect(cubit.state.data!.report.latitude, -1.4693);
      expect(cubit.state.data!.report.longitude, -78.8169);
      expect(cubit.state.data!.position.altitude, 5300);
    });

    test('Si la API falla queda en error y "Reintentar" se recupera', () async {
      await tracking.shareCurrentPosition('andinista-01');
      weather.failWith = const ConnectionFailure();

      await cubit.load();
      expect(cubit.state.status, WeatherStatus.failure);

      weather.failWith = null;
      await cubit.load();
      expect(cubit.state.status, WeatherStatus.loaded);
      expect(weather.calls, 2);
    });
  });
}
