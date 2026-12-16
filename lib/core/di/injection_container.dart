import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/chat_usecases.dart';
import '../../features/chat/presentation/bloc/chat_cubit.dart';
import '../../features/fall_detection/data/datasources/fall_events_remote_datasource.dart';
import '../../features/fall_detection/data/datasources/real_accelerometer_datasource.dart';
import '../../features/fall_detection/data/datasources/simulated_accelerometer_datasource.dart';
import '../../features/fall_detection/data/repositories/accelerometer_repository_impl.dart';
import '../../features/fall_detection/data/repositories/fall_detection_repository_impl.dart';
import '../../features/fall_detection/domain/repositories/accelerometer_repository.dart';
import '../../features/fall_detection/domain/repositories/fall_detection_repository.dart';
import '../../features/fall_detection/domain/usecases/accelerometer_usecases.dart';
import '../../features/fall_detection/domain/usecases/fall_detection_usecases.dart';
import '../../features/fall_detection/presentation/bloc/fall_alerts_cubit.dart';
import '../../features/fall_detection/presentation/bloc/fall_monitor_cubit.dart';
import '../../features/fall_detection/presentation/bloc/sensor_simulator_cubit.dart';
import '../../features/session/data/repositories/demo_session_repository.dart';
import '../../features/session/domain/entities/app_user.dart';
import '../../features/session/domain/repositories/session_repository.dart';
import '../../features/session/domain/usecases/session_usecases.dart';
import '../../features/session/presentation/bloc/session_cubit.dart';
import '../../features/tracking/data/datasources/device_location_datasource.dart';
import '../../features/tracking/data/datasources/positions_remote_datasource.dart';
import '../../features/tracking/data/repositories/tracking_repository_impl.dart';
import '../../features/tracking/domain/repositories/tracking_repository.dart';
import '../../features/tracking/domain/usecases/tracking_usecases.dart';
import '../../features/tracking/presentation/bloc/climber_track_cubit.dart';
import '../../features/tracking/presentation/bloc/location_sharing_cubit.dart';
import '../../features/weather/data/datasources/open_meteo_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../../features/weather/domain/usecases/get_weather_at_climber.dart';
import '../../features/weather/presentation/bloc/weather_cubit.dart';
import '../constants/demo_data.dart';

/// Service locator. Cada feature registra, de afuera hacia adentro:
/// Cubit → UseCases → Repository → DataSources → externos.
///
/// Todo es perezoso: nada toca Supabase ni sensores hasta que se usa, y las
/// pruebas pueden reemplazar repositorios antes de crearlos.
final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  _session();
  _tracking();
  _weather();
  _chat();
  _fallDetection();

  // ---- Externos ----
  sl
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<http.Client>(http.Client.new);
}

void _session() {
  sl
    ..registerLazySingleton(
      () => SessionCubit(enterWithRole: sl(), exitSession: sl()),
    )
    ..registerLazySingleton(() => EnterWithRole(sl()))
    ..registerLazySingleton(() => ExitSession(sl()))
    ..registerLazySingleton<SessionRepository>(DemoSessionRepository.new);
}

void _tracking() {
  sl
    // Singletons: siguen vivos al cambiar de pantalla; la sesión los
    // arranca y los detiene.
    ..registerLazySingleton(
      () => LocationSharingCubit(
        checkAccess: sl(),
        requestAccess: sl(),
        openSettings: sl(),
        sharePosition: sl(),
      ),
    )
    ..registerLazySingleton(() => ClimberTrackCubit(watchTrack: sl()))
    ..registerLazySingleton(() => CheckLocationAccess(sl()))
    ..registerLazySingleton(() => RequestLocationAccess(sl()))
    ..registerLazySingleton(() => OpenLocationSettings(sl()))
    ..registerLazySingleton(() => ShareCurrentPosition(sl()))
    ..registerLazySingleton(() => WatchClimberTrack(sl()))
    ..registerLazySingleton(() => GetLatestClimberPosition(sl()))
    ..registerLazySingleton<TrackingRepository>(
      () => TrackingRepositoryImpl(device: sl(), remote: sl()),
    )
    ..registerLazySingleton<DeviceLocationDataSource>(
      () => const GeolocatorLocationDataSource(),
    )
    ..registerLazySingleton<PositionsRemoteDataSource>(
      () => SupabasePositionsDataSource(sl()),
    );
}

void _weather() {
  sl
    // Uno por pantalla: carga el clima al abrir.
    ..registerFactory(
      () => WeatherCubit(getWeather: sl(), climberId: DemoData.climber.id),
    )
    ..registerLazySingleton(
      () => GetWeatherAtClimber(tracking: sl(), weather: sl()),
    )
    ..registerLazySingleton<WeatherRepository>(
      () => WeatherRepositoryImpl(sl()),
    )
    ..registerLazySingleton<WeatherRemoteDataSource>(
      () => OpenMeteoDataSource(sl()),
    );
}

void _chat() {
  sl
    // Uno por pantalla de chat, con el usuario de la sesión.
    ..registerFactoryParam<ChatCubit, AppUser, void>(
      (AppUser user, _) => ChatCubit(
        watchMessages: sl(),
        sendMessage: sl(),
        user: user,
        conversationId: DemoData.conversationId,
      ),
    )
    ..registerLazySingleton(() => WatchMessages(sl()))
    ..registerLazySingleton(() => SendMessage(sl()))
    ..registerLazySingleton<ChatRepository>(() => ChatRepositoryImpl(sl()))
    ..registerLazySingleton<ChatRemoteDataSource>(
      () => SupabaseChatDataSource(sl()),
    );
}

void _fallDetection() {
  sl
    ..registerLazySingleton<FallMonitorCubit>(
      () => FallMonitorCubit(
        watchReadings: sl(),
        watchSource: sl(),
        sendFallAlert: sl(),
      ),
    )
    ..registerLazySingleton<SensorSimulatorCubit>(
      () => SensorSimulatorCubit(
        watchSource: sl(),
        setSource: sl(),
        setMagnitude: sl(),
        simulateFall: sl(),
        initialMagnitude: sl<AccelerometerRepository>().simulatedMagnitude,
      ),
    )
    ..registerLazySingleton(
      () => FallAlertsCubit(watchAlerts: sl(), acknowledge: sl()),
    )
    ..registerLazySingleton(() => WatchAccelerationReadings(sl()))
    ..registerLazySingleton(() => WatchSensorSource(sl()))
    ..registerLazySingleton(() => SetSensorSource(sl()))
    ..registerLazySingleton(() => SetSimulatedMagnitude(sl()))
    ..registerLazySingleton(() => SimulateFall(sl()))
    ..registerLazySingleton(
      () => SendFallAlert(falls: sl(), tracking: sl(), chat: sl()),
    )
    ..registerLazySingleton(() => WatchFallAlerts(sl()))
    ..registerLazySingleton(() => AcknowledgeFallAlert(sl()))
    // Aquí se decide de dónde salen las lecturas; la UI no lo sabe.
    ..registerLazySingleton<AccelerometerRepository>(
      () => AccelerometerRepositoryImpl(real: sl(), simulated: sl()),
    )
    ..registerLazySingleton<FallDetectionRepository>(
      () => FallDetectionRepositoryImpl(sl()),
    )
    ..registerLazySingleton<FallEventsRemoteDataSource>(
      () => SupabaseFallEventsDataSource(sl()),
    )
    ..registerLazySingleton<RealAccelerometerDataSource>(
      () => const SensorsPlusAccelerometerDataSource(),
    )
    ..registerLazySingleton<SimulatedAccelerometerDataSource>(
      SimulatedAccelerometerDataSourceImpl.new,
    );
}
