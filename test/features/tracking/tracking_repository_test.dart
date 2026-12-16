import 'dart:async';

import 'package:cumbre_segura/features/tracking/data/datasources/device_location_datasource.dart';
import 'package:cumbre_segura/features/tracking/data/datasources/positions_remote_datasource.dart';
import 'package:cumbre_segura/features/tracking/data/repositories/tracking_repository_impl.dart';
import 'package:cumbre_segura/features/tracking/domain/entities/climber_position.dart';
import 'package:cumbre_segura/features/tracking/domain/entities/location_access.dart';
import 'package:flutter_test/flutter_test.dart';

class _StreamPositions implements PositionsRemoteDataSource {
  final StreamController<List<ClimberPosition>> controller =
      StreamController<List<ClimberPosition>>();

  @override
  Stream<List<ClimberPosition>> watchRecent(String climberId) =>
      controller.stream;

  @override
  Future<ClimberPosition> insert(ClimberPosition position) async => position;

  @override
  Future<ClimberPosition?> latest(String climberId) async => null;
}

class _NoDevice implements DeviceLocationDataSource {
  @override
  Future<LocationAccess> checkAccess() async => LocationAccess.granted;

  @override
  Future<LocationAccess> requestAccess() async => LocationAccess.granted;

  @override
  Future<void> openSettings(LocationAccess access) async {}

  @override
  Future<DeviceFix> currentFix() => throw UnimplementedError();
}

ClimberPosition _at(int minute) => ClimberPosition(
  climberId: 'andinista-01',
  latitude: -0.21,
  longitude: -78.48,
  recordedAt: DateTime.utc(2026, 12, 16, 21, minute),
);

void main() {
  test('El recorrido llega con la posición más nueva primero, '
      'sea cual sea el orden de Supabase', () async {
    final _StreamPositions remote = _StreamPositions();
    final TrackingRepositoryImpl repo = TrackingRepositoryImpl(
      device: _NoDevice(),
      remote: remote,
    );

    // La primera posición de cada lista es la que muestran el mapa y el
    // rescatista como "última posición".
    final Future<List<ClimberPosition>> latest = repo
        .watchTrack('andinista-01')
        .map((result) => result.getOrElse((_) => []).first)
        .take(2)
        .toList();

    // Supabase entrega la más nueva primero; otra fuente podría no hacerlo.
    remote.controller
      ..add([_at(20), _at(19), _at(14)])
      ..add([_at(14), _at(19), _at(20), _at(21)]);

    expect(await latest, [_at(20), _at(21)]);
  });
}
