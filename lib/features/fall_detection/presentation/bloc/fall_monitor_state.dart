part of 'fall_monitor_cubit.dart';

enum FallMonitorStatus {
  /// Aún no se empezó a escuchar el sensor.
  idle,

  /// Escuchando el sensor, sin caída en curso.
  monitoring,

  /// Posible caída: corre la cuenta regresiva para "Estoy bien".
  countdown,

  /// Guardando el evento y avisando al rescatista.
  sendingAlert,

  /// Evento guardado: el rescatista ya lo ve.
  alertSent,

  /// No se pudo guardar (p. ej. sin conexión): se puede reintentar.
  alertFailed,
}

class FallMonitorState extends Equatable {
  const FallMonitorState({
    required this.source,
    this.status = FallMonitorStatus.idle,
    this.reading,
    this.history = const [],
    this.phase = FallPhase.stable,
    this.failure,
    this.secondsLeft = 0,
    this.event,
    this.alertFailure,
  });

  /// Fuente activa. Siempre visible en pantalla.
  final SensorSource source;
  final FallMonitorStatus status;
  final AccelerationReading? reading;

  /// Magnitudes recientes (m/s²) para la gráfica.
  final List<double> history;
  final FallPhase phase;
  final Failure? failure;
  final int secondsLeft;
  final FallEvent? event;

  /// Por qué no se pudo avisar al rescatista.
  final Failure? alertFailure;

  FallMonitorState copyWith({
    SensorSource? source,
    FallMonitorStatus? status,
    AccelerationReading? Function()? reading,
    List<double>? history,
    FallPhase? phase,
    Failure? Function()? failure,
    int? secondsLeft,
    FallEvent? Function()? event,
    Failure? Function()? alertFailure,
  }) {
    return FallMonitorState(
      source: source ?? this.source,
      status: status ?? this.status,
      reading: reading != null ? reading() : this.reading,
      history: history ?? this.history,
      phase: phase ?? this.phase,
      failure: failure != null ? failure() : this.failure,
      secondsLeft: secondsLeft ?? this.secondsLeft,
      event: event != null ? event() : this.event,
      alertFailure: alertFailure != null ? alertFailure() : this.alertFailure,
    );
  }

  @override
  List<Object?> get props => [
    source,
    status,
    reading,
    history,
    phase,
    failure,
    secondsLeft,
    event,
    alertFailure,
  ];
}
