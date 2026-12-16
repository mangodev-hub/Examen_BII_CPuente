/// Excepciones lanzadas por los datasources. Los repositorios las capturan
/// y las convierten en `Failure`.
class ServerException implements Exception {
  const ServerException([this.message]);
  final String? message;

  @override
  String toString() => 'ServerException: $message';
}

class ConnectionException implements Exception {
  const ConnectionException();
}

class SensorException implements Exception {
  const SensorException([this.message]);
  final String? message;
}

class PermissionException implements Exception {
  const PermissionException([this.message]);
  final String? message;
}
