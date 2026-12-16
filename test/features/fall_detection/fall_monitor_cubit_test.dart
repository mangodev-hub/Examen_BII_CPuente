import 'package:clock/clock.dart';
import 'package:cumbre_segura/core/constants/app_constants.dart';
import 'package:cumbre_segura/features/chat/domain/entities/chat_message.dart';
import 'package:cumbre_segura/features/fall_detection/data/datasources/simulated_accelerometer_datasource.dart';
import 'package:cumbre_segura/features/fall_detection/data/repositories/accelerometer_repository_impl.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/acceleration_reading.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/fall_event.dart';
import 'package:cumbre_segura/features/fall_detection/domain/usecases/accelerometer_usecases.dart';
import 'package:cumbre_segura/features/fall_detection/domain/usecases/fall_detection_usecases.dart';
import 'package:cumbre_segura/features/fall_detection/presentation/bloc/fall_monitor_cubit.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late AccelerometerRepositoryImpl accelerometer;
  late FakeFallDetectionRepository falls;
  late FakeTrackingRepository tracking;
  late FakeChatRepository chat;

  FallMonitorCubit build() {
    accelerometer = AccelerometerRepositoryImpl(
      real: FakeRealDataSource(),
      simulated: SimulatedAccelerometerDataSourceImpl(now: clock.now),
      initialSource: SensorSource.simulated,
    );
    falls = FakeFallDetectionRepository();
    tracking = FakeTrackingRepository();
    chat = FakeChatRepository();
    return FallMonitorCubit(
      watchReadings: WatchAccelerationReadings(accelerometer),
      watchSource: WatchSensorSource(accelerometer),
      sendFallAlert: SendFallAlert(
        falls: falls,
        tracking: tracking,
        chat: chat,
      ),
    )..start(climberId: 'andinista-01');
  }

  test('La cuenta regresiva dura 20 segundos', () {
    expect(AppConstants.fallConfirmationSeconds, 20);
  });

  test('Sin respuesta en 20 s: se guarda el evento con la posición y '
      'aparece un mensaje del sistema en el chat', () {
    fakeAsync((FakeAsync async) {
      final FallMonitorCubit cubit = build();
      accelerometer.simulateFall();
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.status, FallMonitorStatus.countdown);
      expect(cubit.state.secondsLeft, 20);

      async.elapse(const Duration(seconds: 10));
      expect(cubit.state.secondsLeft, 10);
      expect(falls.events, isEmpty);

      async.elapse(const Duration(seconds: 10));
      expect(cubit.state.status, FallMonitorStatus.alertSent);

      final FallEvent saved = falls.events.single;
      expect(saved.status, FallStatus.alertSent);
      expect(saved.source, SensorSource.simulated);
      expect(saved.hasPosition, isTrue);
      expect(saved.latitude, tracking.saved.last.latitude);

      final ChatMessage system = chat.messages.single;
      expect(system.isSystem, isTrue);
      expect(system.body, contains('ALERTA'));
      expect(system.body, contains('20 s'));

      cubit.closeAlert();
      expect(cubit.state.status, FallMonitorStatus.monitoring);
      cubit.close();
      async.flushMicrotasks();
    });
  });

  test('"Estoy bien" cancela: no se guarda nada ni se avisa', () {
    fakeAsync((FakeAsync async) {
      final FallMonitorCubit cubit = build();
      accelerometer.simulateFall();
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.status, FallMonitorStatus.countdown);

      cubit.imOk();
      async.elapse(const Duration(seconds: 30));

      expect(cubit.state.status, FallMonitorStatus.monitoring);
      expect(falls.events, isEmpty);
      expect(chat.messages, isEmpty);
      cubit.close();
      async.flushMicrotasks();
    });
  });

  test('Sin conexión: muestra el fallo y "Reintentar" lo envía', () {
    fakeAsync((FakeAsync async) {
      final FallMonitorCubit cubit = build();
      falls.failSave = true;
      accelerometer.simulateFall();
      async.elapse(const Duration(seconds: 22));
      expect(cubit.state.status, FallMonitorStatus.alertFailed);
      expect(chat.messages, isEmpty);

      falls.failSave = false;
      cubit.retryAlert();
      async.flushMicrotasks();
      expect(cubit.state.status, FallMonitorStatus.alertSent);
      expect(falls.events, hasLength(1));
      cubit.close();
      async.flushMicrotasks();
    });
  });

  test('Al cambiar la fuente, la etiqueta cambia y la gráfica se limpia', () {
    fakeAsync((FakeAsync async) {
      final FallMonitorCubit cubit = build();
      async.elapse(const Duration(milliseconds: 200));
      expect(cubit.state.source, SensorSource.simulated);
      expect(cubit.state.history, isNotEmpty);

      accelerometer.setSource(SensorSource.real);
      async.flushMicrotasks();
      expect(cubit.state.source, SensorSource.real);
      expect(cubit.state.history, isEmpty);
      expect(cubit.state.reading, isNull);
      cubit.close();
      async.flushMicrotasks();
    });
  });
}
