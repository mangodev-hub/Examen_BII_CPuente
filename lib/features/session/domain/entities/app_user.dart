import 'package:equatable/equatable.dart';

/// Los dos perfiles de la app.
enum UserRole {
  /// Sube la montaña y comparte su posición.
  climber,

  /// Está de guardia en el refugio y vigila al andinista.
  rescuer,
}

class AppUser extends Equatable {
  const AppUser({required this.id, required this.name, required this.role});

  final String id;
  final String name;
  final UserRole role;

  @override
  List<Object?> get props => [id, name, role];
}
