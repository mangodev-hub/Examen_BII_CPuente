import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/usecases/get_weather_at_climber.dart';

enum WeatherStatus { initial, loading, loaded, noPosition, failure }

class WeatherState extends Equatable {
  const WeatherState({this.status = WeatherStatus.initial, this.data});

  final WeatherStatus status;

  /// Último clima bueno: se sigue mostrando mientras se actualiza.
  final ClimberWeather? data;

  @override
  List<Object?> get props => [status, data];
}

/// Tarjeta del clima del rescatista: carga al abrir y con "Actualizar".
class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit({required this._getWeather, required this.climberId})
    : super(const WeatherState());

  final GetWeatherAtClimber _getWeather;
  final String climberId;

  Future<void> load() async {
    if (state.status == WeatherStatus.loading) return;
    emit(WeatherState(status: WeatherStatus.loading, data: state.data));

    final result = await _getWeather(climberId);
    if (isClosed) return;

    emit(
      result.match(
        (Failure f) => WeatherState(
          status: f is NotFoundFailure
              ? WeatherStatus.noPosition
              : WeatherStatus.failure,
        ),
        (ClimberWeather data) =>
            WeatherState(status: WeatherStatus.loaded, data: data),
      ),
    );
  }
}
