import 'package:fpdart/fpdart.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/stream_either.dart';
import '../../domain/entities/fall_event.dart';
import '../../domain/repositories/fall_detection_repository.dart';
import '../datasources/fall_events_remote_datasource.dart';

class FallDetectionRepositoryImpl implements FallDetectionRepository {
  const FallDetectionRepositoryImpl(this._remote);

  final FallEventsRemoteDataSource _remote;

  @override
  Future<Either<Failure, FallEvent>> saveAlert(FallEvent event) async {
    try {
      return Right(await _remote.insert(event));
    } catch (e) {
      return Left(mapErrorToFailure(e));
    }
  }

  @override
  Stream<Either<Failure, List<FallEvent>>> watchAlerts(String climberId) {
    return _remote
        .watch(climberId)
        .map(
          (List<FallEvent> list) =>
              [...list]..sort((a, b) => b.detectedAt.compareTo(a.detectedAt)),
        )
        .asEither();
  }

  @override
  Future<Either<Failure, Unit>> acknowledge(FallEvent event) async {
    try {
      await _remote.markAcknowledged(event.id);
      return const Right(unit);
    } catch (e) {
      return Left(mapErrorToFailure(e));
    }
  }
}
