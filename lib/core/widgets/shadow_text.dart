import 'package:flutter/material.dart';

class ShadowText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color textColor;
  final Color shadowColor;
  final FontWeight fontWeight;
  final double letterSpacing;
  final Offset shadowOffset;
  final double blurRadius;

  const ShadowText(
      this.text, {
        super.key,
        this.fontSize = 14,
        this.textColor = Colors.white,
        this.shadowColor = Colors.black,
        this.fontWeight = FontWeight.normal,
        this.letterSpacing = 1.0,
        this.shadowOffset = const Offset(2, 2),
        this.blurRadius = 4,
      });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Shadow layer
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = shadowColor,
            fontWeight: fontWeight,
            letterSpacing: letterSpacing,
            shadows: [
              Shadow(
                color: shadowColor.withOpacity(0.5),
                blurRadius: blurRadius,
                offset: shadowOffset,
              ),
            ],
          ),
        ),
        // Main text layer
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor,
            fontWeight: fontWeight,
            letterSpacing: letterSpacing,
          ),
        ),
      ],
    );
  }
}