import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/climber_position.dart';
import '../../domain/entities/location_access.dart';
import '../../domain/usecases/tracking_usecases.dart';

enum SharingStatus {
  /// No se está enviando nada (fuera de la pantalla del andinista).
  idle,

  /// Revisando o pidiendo el permiso.
  checking,

  /// Enviando una posición cada 15 s.
  sharing,

  /// Sin permiso o con el GPS apagado: se explica para qué se necesita.
  blocked,
}

class LocationSharingState extends Equatable {
  const LocationSharingState({
    this.status = SharingStatus.idle,
    this.access,
    this.lastPosition,
    this.failure,
  });

  final SharingStatus status;
  final LocationAccess? access;
  final ClimberPosition? lastPosition;

  /// Último envío fallido (p. ej. sin conexión). Se sigue intentando.
  final Failure? failure;

  LocationSharingState copyWith({
    SharingStatus? status,
    LocationAccess? access,
    ClimberPosition? lastPosition,
    Failure? Function()? failure,
  }) {
    return LocationSharingState(
      status: status ?? this.status,
      access: access ?? this.access,
      lastPosition: lastPosition ?? this.lastPosition,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, access, lastPosition, failure];
}

/// Lado andinista: pide el permiso y guarda la posición cada 15 s.
class LocationSharingCubit extends Cubit<LocationSharingState> {
  LocationSharingCubit({
    required this._checkAccess,
    required this._requestAccess,
    required this._openSettings,
    required this._sharePosition,
    this.interval = AppConstants.locationInterval,
  }) : super(const LocationSharingState());

  final CheckLocationAccess _checkAccess;
  final RequestLocationAccess _requestAccess;
  final OpenLocationSettings _openSettings;
  final ShareCurrentPosition _sharePosition;
  final Duration interval;

  String? _climberId;
  Timer? _timer;
  bool _sending = false;

  bool get _active => _climberId != null;

  /// Al entrar como andinista.
  Future<void> start(String climberId) async {
    if (_active) return;
    _climberId = climberId;
    emit(state.copyWith(status: SharingStatus.checking));

    LocationAccess access = await _checkAccess();
    if (access == LocationAccess.denied) access = await _requestAccess();
    _apply(access);
  }

  /// Botón del mensaje de permiso: vuelve a pedirlo o abre los ajustes.
  Future<void> fixAccess() async {
    if (!_active) return;
    final LocationAccess? access = state.access;

    if (access == LocationAccess.deniedForever ||
        access == LocationAccess.serviceDisabled) {
      await _openSettings(access!);
      return; // Se revisa de nuevo al volver a la app (recheck).
    }
    _apply(await _requestAccess());
  }

  /// Al volver de los ajustes del teléfono.
  Future<void> recheck() async {
    if (!_active || state.status != SharingStatus.blocked) return;
    _apply(await _checkAccess());
  }

  void _apply(LocationAccess access) {
    if (!_active) return; // Salió mientras se pedía el permiso.

    if (access != LocationAccess.granted) {
      _timer?.cancel();
      _timer = null;
      emit(state.copyWith(status: SharingStatus.blocked, access: access));
      return;
    }

    emit(state.copyWith(status: SharingStatus.sharing, access: access));
    if (_timer != null) return;
    _shareNow();
    _timer = Timer.periodic(interval, (_) => _shareNow());
  }

  Future<void> _shareNow() async {
    final String? climberId = _climberId;
    if (climberId == null || _sending) return;

    _sending = true;
    final Either<Failure, ClimberPosition> result = await _sharePosition(
      climberId,
    );
    _sending = false;
    if (!_active) return;

    result.match(
      (Failure failure) {
        if (failure is PermissionFailure) {
          _apply(LocationAccess.denied);
        } else {
          emit(state.copyWith(failure: () => failure));
        }
      },
      (ClimberPosition position) {
        emit(state.copyWith(lastPosition: position, failure: () => null));
      },
    );
  }

  /// Al salir: deja de enviar posiciones.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _climberId = null;
    emit(const LocationSharingState());
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
