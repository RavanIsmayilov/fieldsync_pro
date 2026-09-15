import 'package:flutter/material.dart';

class AppTypography {
  const AppTypography._();

  static const String fontFamily = 'Inter';

  static TextTheme textTheme(Color onSurface) {
    return TextTheme(
      displayLarge: TextStyle(fontSize: 40, fontWeight: FontWeight.w700, height: 1.15, color: onSurface, letterSpacing: -0.5),
      displayMedium: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, height: 1.18, color: onSurface, letterSpacing: -0.4),
      displaySmall: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, height: 1.2, color: onSurface),
      headlineLarge: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.22, color: onSurface),
      headlineMedium: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25, color: onSurface),
      headlineSmall: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, height: 1.28, color: onSurface),
      titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, height: 1.3, color: onSurface),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35, color: onSurface),
      titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35, color: onSurface),
      bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: onSurface),
      bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: onSurface),
      bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.45, color: onSurface),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3, color: onSurface, letterSpacing: 0.1),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.3, color: onSurface, letterSpacing: 0.2),
      labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, height: 1.3, color: onSurface, letterSpacing: 0.3),
    );
  }
}
