import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../chat/domain/entities/chat_message.dart';
import '../../../chat/domain/repositories/chat_repository.dart';
import '../../../tracking/domain/entities/climber_position.dart';
import '../../../tracking/domain/repositories/tracking_repository.dart';
import '../entities/acceleration_reading.dart';
import '../entities/fall_event.dart';
import '../repositories/fall_detection_repository.dart';

/// La cuenta regresiva llegó a cero (o el andinista pidió ayuda):
/// 1. toma la posición actual (o la última enviada),
/// 2. guarda el evento con esa posición,
/// 3. publica un mensaje del sistema en el chat.
class SendFallAlert implements UseCase<FallEvent, SendFallAlertParams> {
  const SendFallAlert({
    required this._falls,
    required this._tracking,
    required this._chat,
  });

  final FallDetectionRepository _falls;
  final TrackingRepository _tracking;
  final ChatRepository _chat;

  static const String systemSenderId = 'sistema';

  @override
  Future<Either<Failure, FallEvent>> call(SendFallAlertParams params) async {
    final FallEvent event = params.event;

    // 1. Posición: una lectura nueva del GPS (también mueve el marcador del
    //    rescatista); si no se puede, la última que se envió.
    final ClimberPosition? position = (await _tracking.shareCurrentPosition(
      event.climberId,
    )).match((_) => _tracking.lastSharedPosition, (ClimberPosition p) => p);

    // 2. Guardar el evento.
    final Either<Failure, FallEvent> saved = await _falls.saveAlert(
      event.copyWith(
        status: FallStatus.alertSent,
        latitude: position?.latitude,
        longitude: position?.longitude,
        altitude: position?.altitude,
      ),
    );

    // 3. Mensaje del sistema. Si falla, el evento ya quedó guardado y el
    //    rescatista igual ve la alerta en su pantalla.
    return saved.match((Failure f) async => Left(f), (FallEvent e) async {
      await _chat.sendMessage(
        conversationId: params.conversationId,
        senderId: systemSenderId,
        senderRole: ChatSenderRole.system,
        body: systemMessageFor(e, params.confirmationSeconds),
      );
      return Right(e);
    });
  }

  static String systemMessageFor(FallEvent event, int confirmationSeconds) {
    final String time = DateFormat('HH:mm:ss').format(event.detectedAt);
    final String simulated = event.source == SensorSource.simulated
        ? ' (SIMULADA)'
        : '';
    final String where = event.hasPosition
        ? 'Posición: ${event.latitude!.toStringAsFixed(5)}, '
              '${event.longitude!.toStringAsFixed(5)}'
              '${event.altitude == null ? '' : ' · ${event.altitude!.round()} m'}.'
        : 'Posición no disponible.';

    return 'ALERTA: posible caída$simulated del andinista a las $time. '
        'No respondió en $confirmationSeconds s. $where';
  }
}

class SendFallAlertParams extends Equatable {
  const SendFallAlertParams({
    required this.event,
    required this.conversationId,
    required this.confirmationSeconds,
  });

  final FallEvent event;
  final String conversationId;
  final int confirmationSeconds;

  @override
  List<Object?> get props => [event, conversationId, confirmationSeconds];
}

/// Rescatista: alertas de caída del andinista. Params: id del andinista.
class WatchFallAlerts implements StreamUseCase<List<FallEvent>, String> {
  const WatchFallAlerts(this._repository);

  final FallDetectionRepository _repository;

  @override
  Stream<Either<Failure, List<FallEvent>>> call(String climberId) {
    return _repository.watchAlerts(climberId);
  }
}

/// Rescatista: "Enterado".
class AcknowledgeFallAlert implements UseCase<Unit, FallEvent> {
  const AcknowledgeFallAlert(this._repository);

  final FallDetectionRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(FallEvent event) {
    return _repository.acknowledge(event);
  }
}
