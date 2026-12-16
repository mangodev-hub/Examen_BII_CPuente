import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../entities/weather_report.dart';

abstract interface class WeatherRepository {
  Future<Either<Failure, WeatherReport>> getWeatherAt({
    required double latitude,
    required double longitude,
  });
}
