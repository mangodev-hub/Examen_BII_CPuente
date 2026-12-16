import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/constants/demo_data.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/acceleration_reading.dart';
import '../../domain/entities/fall_event.dart';
import '../../domain/services/fall_detector.dart';
import '../../domain/usecases/accelerometer_usecases.dart';
import '../../domain/usecases/fall_detection_usecases.dart';

part 'fall_monitor_state.dart';

/// Escucha el acelerómetro, corre el detector y maneja la cuenta regresiva.
/// No sabe ni le importa si la lectura es real o simulada: solo la muestra.
class FallMonitorCubit extends Cubit<FallMonitorState> {
  FallMonitorCubit({
    required this._watchReadings,
    required WatchSensorSource watchSource,
    required this._sendFallAlert,
    FallDetector? detector,
    this.confirmationSeconds = AppConstants.fallConfirmationSeconds,
  }) : _watchSource = watchSource,
       _detector = detector ?? FallDetector(),
       super(FallMonitorState(source: watchSource.current));

  /// ≈ 3 s de lecturas a 50 Hz.
  static const int historyLength = 150;

  final WatchAccelerationReadings _watchReadings;
  final WatchSensorSource _watchSource;
  final SendFallAlert _sendFallAlert;
  final FallDetector _detector;
  final int confirmationSeconds;

  StreamSubscription<Either<Failure, AccelerationReading>>? _readingSub;
  StreamSubscription<SensorSource>? _sourceSub;
  Timer? _countdown;

  String? _climberId;

  /// Al entrar como andinista. Se puede llamar varias veces.
  void start({required String climberId}) {
    _climberId = climberId;
    if (_readingSub != null) return;

    _sourceSub = _watchSource().listen(_onSourceChanged);
    _readingSub = _watchReadings(const NoParams()).listen(
      (Either<Failure, AccelerationReading> result) =>
          result.match(_onFailure, _onReading),
    );
    emit(state.copyWith(status: FallMonitorStatus.monitoring));
  }

  /// Deja de escuchar el sensor. Los `cancel()` de streams broadcast no se
  /// esperan: terminan al instante (y esperarlos cuelga `testWidgets`).
  void stop() {
    _countdown?.cancel();
    _readingSub?.cancel();
    _sourceSub?.cancel();
    _readingSub = null;
    _sourceSub = null;
    _climberId = null;
    _detector.reset();
    emit(FallMonitorState(source: state.source));
  }

  void _onSourceChanged(SensorSource source) {
    // Lecturas de otra fuente no se mezclan en la gráfica ni en el detector.
    _detector.reset();
    emit(
      state.copyWith(
        source: source,
        reading: () => null,
        history: const [],
        phase: FallPhase.stable,
        failure: () => null,
      ),
    );
  }

  void _onFailure(Failure failure) {
    emit(state.copyWith(failure: () => failure, reading: () => null));
  }

  void _onReading(AccelerationReading reading) {
    final FallPhase phase = _detector.process(reading);

    final List<double> history = [...state.history, reading.magnitude];
    if (history.length > historyLength) {
      history.removeRange(0, history.length - historyLength);
    }

    emit(
      state.copyWith(
        source: reading.source,
        reading: () => reading,
        history: history,
        phase: phase,
        failure: () => null,
      ),
    );

    if (phase == FallPhase.fallDetected &&
        state.status == FallMonitorStatus.monitoring &&
        _climberId != null) {
      _startCountdown(reading);
    }
  }

  void _startCountdown(AccelerationReading reading) {
    final FallEvent event = FallEvent(
      id: '',
      climberId: _climberId!,
      detectedAt: reading.timestamp,
      status: FallStatus.awaitingConfirmation,
      source: reading.source,
    );

    emit(
      state.copyWith(
        status: FallMonitorStatus.countdown,
        secondsLeft: confirmationSeconds,
        event: () => event,
      ),
    );

    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      final int left = state.secondsLeft - 1;
      if (left <= 0) {
        timer.cancel();
        requestHelp();
      } else {
        emit(state.copyWith(secondsLeft: left));
      }
    });
  }

  /// El andinista tocó "Estoy bien": no se avisa a nadie.
  void imOk() {
    final FallEvent? event = state.event;
    if (state.status != FallMonitorStatus.countdown || event == null) return;

    _countdown?.cancel();
    _detector.reset();
    emit(
      state.copyWith(
        status: FallMonitorStatus.monitoring,
        secondsLeft: 0,
        event: () => event.copyWith(status: FallStatus.dismissedByClimber),
      ),
    );
  }

  /// La cuenta llegó a cero, o el andinista tocó "Necesito ayuda".
  Future<void> requestHelp() async {
    if (state.status != FallMonitorStatus.countdown) return;
    _countdown?.cancel();
    await _send();
  }

  /// Reintenta el envío si falló (p. ej. sin conexión).
  Future<void> retryAlert() async {
    if (state.status != FallMonitorStatus.alertFailed) return;
    await _send();
  }

  Future<void> _send() async {
    final FallEvent? event = state.event;
    if (event == null) return;

    emit(
      state.copyWith(status: FallMonitorStatus.sendingAlert, secondsLeft: 0),
    );
    final Either<Failure, FallEvent> result = await _sendFallAlert(
      SendFallAlertParams(
        event: event,
        conversationId: DemoData.conversationId,
        confirmationSeconds: confirmationSeconds,
      ),
    );
    if (isClosed || state.status != FallMonitorStatus.sendingAlert) return;

    emit(
      result.match(
        (Failure f) => state.copyWith(
          status: FallMonitorStatus.alertFailed,
          alertFailure: () => f,
        ),
        (FallEvent saved) => state.copyWith(
          status: FallMonitorStatus.alertSent,
          event: () => saved,
          alertFailure: () => null,
        ),
      ),
    );
  }

  /// El andinista cerró el aviso; volver a vigilar.
  void closeAlert() {
    if (state.status != FallMonitorStatus.alertSent &&
        state.status != FallMonitorStatus.alertFailed) {
      return;
    }
    _detector.reset();
    emit(
      state.copyWith(
        status: FallMonitorStatus.monitoring,
        alertFailure: () => null,
      ),
    );
  }

  @override
  Future<void> close() async {
    _countdown?.cancel();
    _readingSub?.cancel();
    _sourceSub?.cancel();
    return super.close();
  }
}
