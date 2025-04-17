import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';

class BombFlash extends PositionComponent with HasGameRef {
  BombFlash(Vector2 position) : super(
    position: position,
    size: Vector2.all(1000),
    anchor: Anchor.center,
  );

  @override
  Future<void> onLoad() async {
    final flash = RectangleComponent(
      size: size,
      paint: Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    )..anchor = Anchor.center;

    add(flash);

    flash.add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.3),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 300));
    removeFromParent();
  }
}