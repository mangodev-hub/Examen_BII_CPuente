import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/weather_report.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/open_meteo_datasource.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._remote);

  final WeatherRemoteDataSource _remote;

  @override
  Future<Either<Failure, WeatherReport>> getWeatherAt({
    required double latitude,
    required double longitude,
  }) async {
    try {
      return Right(await _remote.currentAt(latitude, longitude));
    } catch (e) {
      return Left(mapErrorToFailure(e));
    }
  }
}
