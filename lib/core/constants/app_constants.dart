abstract final class AppConstants {
  static const String appName = 'Cumbre Segura';

  /// Segundos que tiene el andinista para tocar "Estoy bien" antes de que
  /// la posible caída se notifique al rescatista.
  static const int fallConfirmationSeconds = 20;

  /// Cada cuánto el andinista guarda su posición.
  static const Duration locationInterval = Duration(seconds: 15);

  /// Posiciones recientes que el rescatista ve como recorrido en el mapa.
  static const int trackLength = 100;

  /// Tiempo tras marcar una caída como vista en que el avatar del rescatista
  /// se muestra "en camino".
  static const Duration rescueWindow = Duration(hours: 3);

  /// Horas de oscuridad (de 18:00 a 05:59) en que el avatar del andinista
  /// lleva la linterna encendida: el ascenso a cumbre empieza de madrugada.
  static bool isNightHour(int hour) => hour >= 18 || hour < 6;

  /// Identifica la app ante los servidores de teselas de OpenStreetMap.
  static const String userAgentPackageName = 'com.cumbresegura.cumbre_segura';
}
