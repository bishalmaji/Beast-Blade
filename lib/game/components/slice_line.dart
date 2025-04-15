import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

class SliceLine extends PositionComponent with HasGameRef {
  SliceLine(Vector2 position) : super(
    position: position - Vector2(35, 2), // Adjusted for larger fruits
    size: Vector2(70, 3), // Thicker slice line
  );

  @override
  Future<void> onLoad() async {
    // Use a component that supports opacity
    final line = RectangleComponent(
      size: size,
      paint: Paint()
        ..color = Colors.red
        ..style = PaintingStyle.fill
        ..strokeWidth = 3, // Thicker line
    )..anchor = Anchor.center;

    add(line);

    // Apply opacity effect to the line component
    line.add(
        OpacityEffect.fadeOut(
          EffectController(duration: 0.3),
        ));

        await Future.delayed(const Duration(milliseconds: 300));
    removeFromParent();
  }
}