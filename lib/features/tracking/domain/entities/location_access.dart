/// Estado del permiso de ubicación en el teléfono del andinista.
enum LocationAccess {
  granted,

  /// Negado, pero se puede volver a pedir.
  denied,

  /// Negado para siempre: solo se cambia desde los ajustes del teléfono.
  deniedForever,

  /// El GPS del teléfono está apagado.
  serviceDisabled,
}
