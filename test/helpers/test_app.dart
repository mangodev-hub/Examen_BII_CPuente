import 'package:clock/clock.dart';
import 'package:cumbre_segura/core/di/injection_container.dart';
import 'package:cumbre_segura/core/router/app_router.dart';
import 'package:cumbre_segura/core/router/app_routes.dart';
import 'package:cumbre_segura/features/chat/domain/repositories/chat_repository.dart';
import 'package:cumbre_segura/features/fall_detection/data/datasources/real_accelerometer_datasource.dart';
import 'package:cumbre_segura/features/fall_detection/data/datasources/simulated_accelerometer_datasource.dart';
import 'package:cumbre_segura/features/fall_detection/domain/repositories/fall_detection_repository.dart';
import 'package:cumbre_segura/features/fall_detection/presentation/bloc/fall_alerts_cubit.dart';
import 'package:cumbre_segura/features/fall_detection/presentation/bloc/fall_monitor_cubit.dart';
import 'package:cumbre_segura/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:cumbre_segura/features/tracking/presentation/bloc/climber_track_cubit.dart';
import 'package:cumbre_segura/features/tracking/presentation/bloc/location_sharing_cubit.dart';
import 'package:cumbre_segura/features/weather/domain/repositories/weather_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'fakes.dart';

/// La app real con sus cubits y casos de uso reales; solo se reemplazan
/// los bordes: Supabase, GPS, Open-Meteo y el acelerómetro físico.
///
/// Todo se registra perezoso: los streams deben crearse dentro de la zona
/// de `testWidgets`, no en `setUp`.
Future<void> setUpTestApp({FakeTrackingRepository Function()? tracking}) async {
  Intl.defaultLocale = 'es'; // como en main()
  await initializeDateFormatting('es');
  await sl.reset();
  await initDependencies();

  sl
    ..allowReassignment = true
    ..registerLazySingleton<RealAccelerometerDataSource>(FakeRealDataSource.new)
    ..registerLazySingleton<SimulatedAccelerometerDataSource>(
      () => SimulatedAccelerometerDataSourceImpl(now: clock.now),
    )
    ..registerLazySingleton<TrackingRepository>(
      tracking ?? FakeTrackingRepository.new,
    )
    ..registerLazySingleton<WeatherRepository>(FakeWeatherRepository.new)
    ..registerLazySingleton<ChatRepository>(FakeChatRepository.new)
    ..registerLazySingleton<FallDetectionRepository>(
      FakeFallDetectionRepository.new,
    )
    ..allowReassignment = false;

  appRouter.go(AppRoutes.roleSelection);
}

FakeRealDataSource get fakeRealSensor =>
    sl<RealAccelerometerDataSource>() as FakeRealDataSource;
FakeTrackingRepository get fakeTracking =>
    sl<TrackingRepository>() as FakeTrackingRepository;
FakeWeatherRepository get fakeWeather =>
    sl<WeatherRepository>() as FakeWeatherRepository;
FakeChatRepository get fakeChat => sl<ChatRepository>() as FakeChatRepository;
FakeFallDetectionRepository get fakeFalls =>
    sl<FallDetectionRepository>() as FakeFallDetectionRepository;

/// Detiene temporizadores y suscripciones de los cubits globales.
void tearDownTestApp() {
  sl<LocationSharingCubit>().stop();
  sl<FallMonitorCubit>().stop();
  sl<ClimberTrackCubit>().stop();
  sl<FallAlertsCubit>().stop();
}

/// Con el simulador o los temporizadores activos la pantalla nunca
/// "se asienta": se avanza el tiempo en pasos fijos.
Future<void> advance(WidgetTester tester, Duration total) async {
  const Duration step = Duration(milliseconds: 50);
  for (Duration t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}
