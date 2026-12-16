import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Traduce cualquier error de la capa data a un [Failure] del dominio.
Failure mapErrorToFailure(Object error) {
  return switch (error) {
    SocketException() ||
    TimeoutException() ||
    ConnectionException() => const ConnectionFailure(),
    PermissionException(:final String? message) => PermissionFailure(
      message ?? 'Permiso denegado',
    ),
    SensorException(:final String? message) => SensorFailure(
      message ?? 'Sensor no disponible',
    ),
    PostgrestException(:final String message) => ServerFailure(message),
    RealtimeSubscribeException() => const ConnectionFailure(
      'Sin conexión en tiempo real',
    ),
    ServerException(:final String? message) => ServerFailure(
      message ?? 'Error del servidor',
    ),
    _ => ServerFailure(error.toString()),
  };
}
