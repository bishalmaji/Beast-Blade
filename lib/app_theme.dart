import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor =  Colors.deepPurple;
  static const Color primaryColorDark = Color(0xFF6C5CE7);

  static const Color accentColor = Color(0xFFFFD500);
  static const Color backgroundColor = Colors.white;
// Main gradients
  static const LinearGradient mainGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF6C5CE7),
      Color(0xFFA66EFA),
      Color(0xFFD191F9),
    ],
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [
      Color(0xFFFF6B6B),
      Color(0xFFFF8E53),
    ],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white54,
      Colors.white10,
    ],
    stops: [0.1, 0.9],
  );

  static const logoBgColor=Color(0xFF272232);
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