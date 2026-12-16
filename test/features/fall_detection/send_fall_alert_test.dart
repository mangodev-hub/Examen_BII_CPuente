import 'package:cumbre_segura/core/error/failures.dart';
import 'package:cumbre_segura/features/chat/domain/entities/chat_message.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/acceleration_reading.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/fall_event.dart';
import 'package:cumbre_segura/features/fall_detection/domain/usecases/fall_detection_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeFallDetectionRepository falls;
  late FakeTrackingRepository tracking;
  late FakeChatRepository chat;
  late SendFallAlert sendFallAlert;

  final FallEvent detected = FallEvent(
    id: '',
    climberId: 'andinista-01',
    detectedAt: DateTime(2026, 12, 16, 14, 32, 5),
    status: FallStatus.awaitingConfirmation,
    source: SensorSource.real,
  );

  SendFallAlertParams params() => SendFallAlertParams(
    event: detected,
    conversationId: 'cotopaxi-guardia',
    confirmationSeconds: 20,
  );

  setUp(() {
    falls = FakeFallDetectionRepository();
    tracking = FakeTrackingRepository();
    chat = FakeChatRepository();
    sendFallAlert = SendFallAlert(falls: falls, tracking: tracking, chat: chat);
  });

  test('Guarda el evento con la posición actual del GPS', () async {
    final Either<Failure, FallEvent> result = await sendFallAlert(params());

    expect(result.isRight(), isTrue);
    final FallEvent saved = falls.events.single;
    expect(saved.latitude, tracking.saved.single.latitude);
    expect(saved.longitude, tracking.saved.single.longitude);
    expect(saved.altitude, tracking.saved.single.altitude);
  });

  test('Si el GPS falla, usa la última posición enviada', () async {
    await tracking.shareCurrentPosition('andinista-01');
    tracking.gpsFails = true;

    await sendFallAlert(params());

    expect(falls.events.single.latitude, tracking.lastSharedPosition!.latitude);
  });

  test('Publica un mensaje del sistema en la conversación', () async {
    await sendFallAlert(params());

    final ChatMessage message = chat.messages.single;
    expect(message.senderRole, ChatSenderRole.system);
    expect(message.conversationId, 'cotopaxi-guardia');
    expect(message.body, contains('14:32:05'));
    expect(message.body, contains('No respondió en 20 s'));
    expect(message.body, contains('Posición:'));
    expect(message.body, isNot(contains('SIMULADA')));
  });

  test(
    'Si no se puede guardar, devuelve el fallo y no escribe en el chat',
    () async {
      falls.failSave = true;

      final Either<Failure, FallEvent> result = await sendFallAlert(params());

      expect(result.getLeft().toNullable(), isA<ConnectionFailure>());
      expect(chat.messages, isEmpty);
    },
  );
}
