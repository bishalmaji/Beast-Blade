import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF8B0000);
  static const Color primaryColorDark = Color(0xFF5F0000);

  static const Color accentColor = Color(0xFFFF4500);
  static const Color backgroundColor = Color(0xFF2E2E2E);

  static ThemeData get theme => ThemeData(
    primaryColor: primaryColor,
    colorScheme: ColorScheme.dark(
      primary: primaryColor,
      secondary: accentColor,
      background: backgroundColor,
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Creepster',
        fontSize: 48,
        color: Colors.white,
        shadows: _textShadows,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'MedievalSharp',
        fontSize: 32,
        color: Colors.white,
        shadows: _textShadows,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'MedievalSharp',
        fontSize: 24,
        color: Colors.white70,
      ),
    ),
  );

  static List<Shadow> get _textShadows => [
    Shadow(
      blurRadius: 4,
      color: Colors.black,
      offset: Offset(2, 2),
    )
  ];
}