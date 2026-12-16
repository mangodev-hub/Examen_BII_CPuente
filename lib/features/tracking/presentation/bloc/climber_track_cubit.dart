import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/climber_position.dart';
import '../../domain/usecases/tracking_usecases.dart';

class ClimberTrackState extends Equatable {
  const ClimberTrackState({
    this.positions = const [],
    this.loading = false,
    this.failure,
  });

  /// La más nueva primero.
  final List<ClimberPosition> positions;
  final bool loading;
  final Failure? failure;

  ClimberPosition? get latest => positions.isEmpty ? null : positions.first;

  @override
  List<Object?> get props => [positions, loading, failure];
}

/// Recorrido del andinista en tiempo real (Supabase Realtime).
/// El marcador del mapa se mueve con cada posición nueva, sin recargar.
class ClimberTrackCubit extends Cubit<ClimberTrackState> {
  ClimberTrackCubit({required this._watchTrack})
    : super(const ClimberTrackState());

  final WatchClimberTrack _watchTrack;

  StreamSubscription<Either<Failure, List<ClimberPosition>>>? _sub;

  void start(String climberId) {
    if (_sub != null) return;
    emit(const ClimberTrackState(loading: true));
    _sub = _watchTrack(climberId).listen(
      (Either<Failure, List<ClimberPosition>> result) => result.match(
        (Failure failure) => emit(
          ClimberTrackState(positions: state.positions, failure: failure),
        ),
        (List<ClimberPosition> positions) =>
            emit(ClimberTrackState(positions: positions)),
      ),
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    emit(const ClimberTrackState());
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
