import 'package:geolocator/geolocator.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/location_access.dart';

class DeviceFix {
  const DeviceFix({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.altitude,
    this.accuracy,
  });

  final double latitude;
  final double longitude;
  final double? altitude;
  final double? accuracy;
  final DateTime timestamp;
}

abstract interface class DeviceLocationDataSource {
  Future<LocationAccess> checkAccess();
  Future<LocationAccess> requestAccess();
  Future<void> openSettings(LocationAccess access);
  Future<DeviceFix> currentFix();
}

class GeolocatorLocationDataSource implements DeviceLocationDataSource {
  const GeolocatorLocationDataSource();

  @override
  Future<LocationAccess> checkAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    return _map(await Geolocator.checkPermission());
  }

  @override
  Future<LocationAccess> requestAccess() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationAccess.serviceDisabled;
    }
    final LocationPermission current = await Geolocator.checkPermission();
    if (current == LocationPermission.deniedForever) {
      return LocationAccess.deniedForever;
    }
    return _map(await Geolocator.requestPermission());
  }

  @override
  Future<void> openSettings(LocationAccess access) async {
    if (access == LocationAccess.serviceDisabled) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }

  @override
  Future<DeviceFix> currentFix() async {
    try {
      final Position p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return DeviceFix(
        latitude: p.latitude,
        longitude: p.longitude,
        // Algunos teléfonos reportan 0 cuando no tienen altitud.
        altitude: p.altitude == 0 ? null : p.altitude,
        accuracy: p.accuracy,
        timestamp: p.timestamp,
      );
    } on PermissionDeniedException {
      throw const PermissionException('Permiso de ubicación denegado');
    } on LocationServiceDisabledException {
      throw const SensorException('El GPS está apagado');
    }
  }

  LocationAccess _map(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse => LocationAccess.granted,
      LocationPermission.deniedForever => LocationAccess.deniedForever,
      LocationPermission.denied ||
      LocationPermission.unableToDetermine => LocationAccess.denied,
    };
  }
}
