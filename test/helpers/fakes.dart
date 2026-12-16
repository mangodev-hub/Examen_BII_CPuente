import 'dart:async';

import 'package:clock/clock.dart';
import 'package:cumbre_segura/core/error/failures.dart';
import 'package:cumbre_segura/features/chat/domain/entities/chat_message.dart';
import 'package:cumbre_segura/features/chat/domain/repositories/chat_repository.dart';
import 'package:cumbre_segura/features/fall_detection/data/datasources/real_accelerometer_datasource.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/acceleration_reading.dart';
import 'package:cumbre_segura/features/fall_detection/domain/entities/fall_event.dart';
import 'package:cumbre_segura/features/fall_detection/domain/repositories/fall_detection_repository.dart';
import 'package:cumbre_segura/features/tracking/domain/entities/climber_position.dart';
import 'package:cumbre_segura/features/tracking/domain/entities/location_access.dart';
import 'package:cumbre_segura/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:cumbre_segura/features/weather/domain/entities/weather_report.dart';
import 'package:cumbre_segura/features/weather/domain/repositories/weather_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Sensor "real" de mentira: solo emite cuando la prueba lo pide.
class FakeRealDataSource implements RealAccelerometerDataSource {
  final StreamController<AccelerationReading> controller =
      StreamController<AccelerationReading>.broadcast();

  void emit(double magnitude) {
    controller.add(
      AccelerationReading(
        x: 0,
        y: 0,
        z: magnitude,
        timestamp: clock.now(),
        source: SensorSource.real,
      ),
    );
  }

  @override
  Stream<AccelerationReading> readings() => controller.stream;
}

/// GPS + tabla `positions` en memoria, con "tiempo real".
class FakeTrackingRepository implements TrackingRepository {
  FakeTrackingRepository({
    this.access = LocationAccess.granted,
    LocationAccess? accessAfterRequest,
  }) : accessAfterRequest = accessAfterRequest ?? access;

  LocationAccess access;
  LocationAccess accessAfterRequest;
  bool gpsFails = false;
  int settingsOpened = 0;

  final List<ClimberPosition> saved = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  ClimberPosition? _last;

  /// Lo que "lee" el GPS: sube 1 m por lectura.
  ClimberPosition _fix(String climberId) => ClimberPosition(
    climberId: climberId,
    latitude: -0.6800 - saved.length * 0.0001,
    longitude: -78.4370,
    altitude: 5000.0 + saved.length,
    accuracy: 5,
    recordedAt: clock.now(),
  );

  /// Simula una posición guardada desde otro teléfono.
  void addRemote(ClimberPosition position) {
    saved.add(position);
    _changes.add(null);
  }

  @override
  Future<LocationAccess> checkAccess() async => access;

  @override
  Future<LocationAccess> requestAccess() async => access = accessAfterRequest;

  @override
  Future<void> openSettings(LocationAccess access) async => settingsOpened++;

  @override
  ClimberPosition? get lastSharedPosition => _last;

  @override
  Future<Either<Failure, ClimberPosition>> shareCurrentPosition(
    String climberId,
  ) async {
    if (gpsFails) return const Left(SensorFailure('GPS sin señal'));
    final ClimberPosition p = _fix(climberId);
    addRemote(p);
    return Right(_last = p);
  }

  List<ClimberPosition> _newestFirst(String climberId) => saved.reversed
      .where((ClimberPosition p) => p.climberId == climberId)
      .toList();

  @override
  Stream<Either<Failure, List<ClimberPosition>>> watchTrack(
    String climberId,
  ) async* {
    yield Right(_newestFirst(climberId));
    yield* _changes.stream.map((_) => Right(_newestFirst(climberId)));
  }

  @override
  Future<Either<Failure, ClimberPosition>> getLatestPosition(
    String climberId,
  ) async {
    final List<ClimberPosition> list = _newestFirst(climberId);
    return list.isEmpty
        ? const Left(NotFoundFailure('Aún no hay posición del andinista'))
        : Right(list.first);
  }
}

class FakeWeatherRepository implements WeatherRepository {
  Failure? failWith;
  int calls = 0;

  @override
  Future<Either<Failure, WeatherReport>> getWeatherAt({
    required double latitude,
    required double longitude,
  }) async {
    calls++;
    if (failWith != null) return Left(failWith!);
    return Right(
      WeatherReport(
        latitude: latitude,
        longitude: longitude,
        temperatureC: -7.4,
        apparentTemperatureC: -15,
        windSpeedKmh: 42,
        windGustsKmh: 65,
        windDirectionDeg: 270,
        condition: WeatherCondition.snow,
        observedAt: clock.now(),
      ),
    );
  }
}

/// Tabla `messages` en memoria, con "tiempo real".
class FakeChatRepository implements ChatRepository {
  final List<ChatMessage> messages = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  bool failSend = false;

  List<ChatMessage> _sorted(String id) =>
      messages.where((m) => m.conversationId == id).toList()
        ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

  @override
  Stream<Either<Failure, List<ChatMessage>>> watchMessages(
    String conversationId,
  ) async* {
    yield Right(_sorted(conversationId));
    yield* _changes.stream.map((_) => Right(_sorted(conversationId)));
  }

  @override
  Future<Either<Failure, Unit>> sendMessage({
    required String conversationId,
    required String senderId,
    required ChatSenderRole senderRole,
    required String body,
    DateTime? at,
  }) async {
    if (failSend) return const Left(ConnectionFailure());
    messages.add(
      ChatMessage(
        id: 'm${messages.length}',
        conversationId: conversationId,
        senderId: senderId,
        senderRole: senderRole,
        body: body,
        sentAt: at ?? clock.now(),
      ),
    );
    _changes.add(null);
    return const Right(unit);
  }
}

/// Tabla `fall_events` en memoria, con "tiempo real".
class FakeFallDetectionRepository implements FallDetectionRepository {
  final List<FallEvent> events = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  bool failSave = false;

  List<FallEvent> _newestFirst(String climberId) =>
      events.where((e) => e.climberId == climberId).toList()
        ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));

  @override
  Future<Either<Failure, FallEvent>> saveAlert(FallEvent event) async {
    if (failSave) return const Left(ConnectionFailure());
    final FallEvent saved = event.copyWith(
      id: 'f${events.length}',
      status: FallStatus.alertSent,
    );
    events.add(saved);
    _changes.add(null);
    return Right(saved);
  }

  @override
  Stream<Either<Failure, List<FallEvent>>> watchAlerts(
    String climberId,
  ) async* {
    yield Right(_newestFirst(climberId));
    yield* _changes.stream.map((_) => Right(_newestFirst(climberId)));
  }

  @override
  Future<Either<Failure, Unit>> acknowledge(FallEvent event) async {
    final int i = events.indexWhere((e) => e.id == event.id);
    events[i] = events[i].copyWith(status: FallStatus.acknowledgedByRescuer);
    _changes.add(null);
    return const Right(unit);
  }
}
