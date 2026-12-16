import 'package:flutter/widgets.dart';

/// Paleta tomada del diseño de referencia (billetera azul + acentos).
abstract final class AppColors {
  // Marca
  static const Color primary = Color(0xFF3B5BFF);
  static const Color primaryDark = Color(0xFF2A44D6);
  static const Color primarySoft = Color(0xFFE8EBFF);
  static const Color frame = Color(0xFFC9CDFA);

  // Superficies
  static const Color background = Color(0xFFF5F6FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFECEDF2);

  // Texto
  static const Color textPrimary = Color(0xFF1B1B29);
  static const Color textSecondary = Color(0xFF6B6F80);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Acentos (las tarjetas de colores del diseño)
  static const Color yellow = Color(0xFFFFD43B);
  static const Color success = Color(0xFF2E9E5B);
  static const Color successSoft = Color(0xFFE3F5EA);
  static const Color warning = Color(0xFFF5A524);
  static const Color warningSoft = Color(0xFFFFF2DC);
  static const Color danger = Color(0xFFE5383B);
  static const Color dangerSoft = Color(0xFFFDE5E5);
}
