import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/climber_position.dart';
import '../entities/location_access.dart';
import '../repositories/tracking_repository.dart';

class CheckLocationAccess {
  const CheckLocationAccess(this._repository);

  final TrackingRepository _repository;

  Future<LocationAccess> call() => _repository.checkAccess();
}

class RequestLocationAccess {
  const RequestLocationAccess(this._repository);

  final TrackingRepository _repository;

  Future<LocationAccess> call() => _repository.requestAccess();
}

class OpenLocationSettings {
  const OpenLocationSettings(this._repository);

  final TrackingRepository _repository;

  Future<void> call(LocationAccess access) => _repository.openSettings(access);
}

/// Andinista: lee el GPS y guarda la posición. Params: id del andinista.
class ShareCurrentPosition implements UseCase<ClimberPosition, String> {
  const ShareCurrentPosition(this._repository);

  final TrackingRepository _repository;

  @override
  Future<Either<Failure, ClimberPosition>> call(String climberId) {
    return _repository.shareCurrentPosition(climberId);
  }
}

/// Rescatista: recorrido en tiempo real. Params: id del andinista.
class WatchClimberTrack
    implements StreamUseCase<List<ClimberPosition>, String> {
  const WatchClimberTrack(this._repository);

  final TrackingRepository _repository;

  @override
  Stream<Either<Failure, List<ClimberPosition>>> call(String climberId) {
    return _repository.watchTrack(climberId);
  }
}

/// Params: id del andinista.
class GetLatestClimberPosition implements UseCase<ClimberPosition, String> {
  const GetLatestClimberPosition(this._repository);

  final TrackingRepository _repository;

  @override
  Future<Either<Failure, ClimberPosition>> call(String climberId) {
    return _repository.getLatestPosition(climberId);
  }
}
