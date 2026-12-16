import 'package:equatable/equatable.dart';

/// Errores que el dominio entiende. La capa data traduce excepciones a estos.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Sin datos móviles / Starlink caído.
final class ConnectionFailure extends Failure {
  const ConnectionFailure([super.message = 'Sin conexión']);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error del servidor']);
}

/// GPS, acelerómetro u otro sensor sin permiso o no disponible.
final class SensorFailure extends Failure {
  const SensorFailure([super.message = 'Sensor no disponible']);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permiso denegado']);
}

/// Se pidió algo que todavía no existe (p. ej. una posición del andinista).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Sin datos']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Dato no válido']);
}
