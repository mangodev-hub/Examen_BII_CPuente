import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/acceleration_reading.dart';
import '../../domain/usecases/accelerometer_usecases.dart';

class SensorSimulatorState extends Equatable {
  const SensorSimulatorState({required this.source, required this.magnitude});

  final SensorSource source;

  /// Valor del deslizador en m/s².
  final double magnitude;

  bool get isSimulated => source == SensorSource.simulated;

  @override
  List<Object?> get props => [source, magnitude];
}

/// Controles del simulador: interruptor, deslizador y "Simular caída".
/// Vive fuera de la pantalla de monitoreo.
class SensorSimulatorCubit extends Cubit<SensorSimulatorState> {
  SensorSimulatorCubit({
    required WatchSensorSource watchSource,
    required this._setSource,
    required this._setMagnitude,
    required this._simulateFall,
    required double initialMagnitude,
  }) : super(
         SensorSimulatorState(
           source: watchSource.current,
           magnitude: initialMagnitude,
         ),
       ) {
    _sourceSub = watchSource().listen(
      (SensorSource source) => emit(
        SensorSimulatorState(source: source, magnitude: state.magnitude),
      ),
    );
  }

  final SetSensorSource _setSource;
  final SetSimulatedMagnitude _setMagnitude;
  final SimulateFall _simulateFall;
  late final StreamSubscription<SensorSource> _sourceSub;

  void setSimulated(bool simulated) {
    _setSource(simulated ? SensorSource.simulated : SensorSource.real);
  }

  void setMagnitude(double magnitude) {
    _setMagnitude(magnitude);
    emit(SensorSimulatorState(source: state.source, magnitude: magnitude));
  }

  void simulateFall() {
    if (!state.isSimulated) return;
    _simulateFall();
  }

  @override
  Future<void> close() async {
    _sourceSub.cancel();
    return super.close();
  }
}
