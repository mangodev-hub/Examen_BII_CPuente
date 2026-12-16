import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../tracking/domain/entities/climber_position.dart';
import '../../../tracking/domain/repositories/tracking_repository.dart';
import '../entities/weather_report.dart';
import '../repositories/weather_repository.dart';

class ClimberWeather extends Equatable {
  const ClimberWeather({required this.position, required this.report});

  final ClimberPosition position;
  final WeatherReport report;

  @override
  List<Object?> get props => [position, report];
}

/// Rescatista: clima en la última posición conocida del andinista.
/// Params: id del andinista.
///
/// Falla con [NotFoundFailure] si el andinista aún no envió posiciones.
class GetWeatherAtClimber implements UseCase<ClimberWeather, String> {
  const GetWeatherAtClimber({required this._tracking, required this._weather});

  final TrackingRepository _tracking;
  final WeatherRepository _weather;

  @override
  Future<Either<Failure, ClimberWeather>> call(String climberId) async {
    final Either<Failure, ClimberPosition> position = await _tracking
        .getLatestPosition(climberId);

    return position.match((Failure failure) async => Left(failure), (
      ClimberPosition p,
    ) async {
      final Either<Failure, WeatherReport> report = await _weather.getWeatherAt(
        latitude: p.latitude,
        longitude: p.longitude,
      );
      return report.map(
        (WeatherReport r) => ClimberWeather(position: p, report: r),
      );
    });
  }
}
