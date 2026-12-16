import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/fall_event.dart';
import '../../domain/usecases/fall_detection_usecases.dart';

class FallAlertsState extends Equatable {
  const FallAlertsState({this.events = const [], this.failure});

  /// El más nuevo primero.
  final List<FallEvent> events;
  final Failure? failure;

  /// Alertas que el rescatista todavía no marcó como vistas.
  List<FallEvent> get pending =>
      events.where((FallEvent e) => e.status == FallStatus.alertSent).toList();

  @override
  List<Object?> get props => [events, failure];
}

/// Lado rescatista: alertas de caída en tiempo real.
class FallAlertsCubit extends Cubit<FallAlertsState> {
  FallAlertsCubit({required this._watchAlerts, required this._acknowledge})
    : super(const FallAlertsState());

  final WatchFallAlerts _watchAlerts;
  final AcknowledgeFallAlert _acknowledge;

  StreamSubscription<Either<Failure, List<FallEvent>>>? _sub;

  void start(String climberId) {
    _sub ??= _watchAlerts(climberId).listen(
      (Either<Failure, List<FallEvent>> result) => result.match(
        (Failure f) => emit(FallAlertsState(events: state.events, failure: f)),
        (List<FallEvent> events) => emit(FallAlertsState(events: events)),
      ),
    );
  }

  /// "Enterado". El cambio llega de vuelta por Realtime.
  Future<void> acknowledge(FallEvent event) async {
    final Either<Failure, Unit> result = await _acknowledge(event);
    if (isClosed) return;
    result.match(
      (Failure f) => emit(FallAlertsState(events: state.events, failure: f)),
      (_) {},
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    emit(const FallAlertsState());
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
