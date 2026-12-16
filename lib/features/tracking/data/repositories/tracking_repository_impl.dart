import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/stream_either.dart';
import '../../domain/entities/climber_position.dart';
import '../../domain/entities/location_access.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/device_location_datasource.dart';
import '../datasources/positions_remote_datasource.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  TrackingRepositoryImpl({required this._device, required this._remote});

  final DeviceLocationDataSource _device;
  final PositionsRemoteDataSource _remote;

  ClimberPosition? _lastShared;

  @override
  ClimberPosition? get lastSharedPosition => _lastShared;

  @override
  Future<LocationAccess> checkAccess() => _device.checkAccess();

  @override
  Future<LocationAccess> requestAccess() => _device.requestAccess();

  @override
  Future<void> openSettings(LocationAccess access) {
    return _device.openSettings(access);
  }

  @override
  Future<Either<Failure, ClimberPosition>> shareCurrentPosition(
    String climberId,
  ) async {
    try {
      final DeviceFix fix = await _device.currentFix();
      final ClimberPosition saved = await _remote.insert(
        ClimberPosition(
          climberId: climberId,
          latitude: fix.latitude,
          longitude: fix.longitude,
          altitude: fix.altitude,
          accuracy: fix.accuracy,
          recordedAt: fix.timestamp,
        ),
      );
      _lastShared = saved;
      return Right(saved);
    } catch (e) {
      return Left(mapErrorToFailure(e));
    }
  }

  @override
  Stream<Either<Failure, List<ClimberPosition>>> watchTrack(String climberId) {
    return _remote
        .watchRecent(climberId)
        // La más nueva primero, sin depender del orden que entregue la fuente.
        .map(
          (List<ClimberPosition> list) => [...list]
            ..sort(
              (ClimberPosition a, ClimberPosition b) =>
                  b.recordedAt.compareTo(a.recordedAt),
            ),
        )
        .asEither();
  }

  @override
  Future<Either<Failure, ClimberPosition>> getLatestPosition(
    String climberId,
  ) async {
    try {
      final ClimberPosition? latest = await _remote.latest(climberId);
      if (latest == null) {
        return const Left(NotFoundFailure('Aún no hay posición del andinista'));
      }
      return Right(latest);
    } catch (e) {
      return Left(mapErrorToFailure(e));
    }
  }
}
