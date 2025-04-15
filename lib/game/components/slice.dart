import 'package:flame/components.dart';
import 'package:flame/effects.dart';

class FruitSlice extends PositionComponent with HasGameRef {
  final Vector2 velocity;
  final Sprite sprite;
  final double angularSpeed;

  FruitSlice({
    required super.position,
    required this.velocity,
    required this.sprite,
    required this.angularSpeed,
  }) : super(size: Vector2(60, 50), anchor: Anchor.center); // 60x50 (half of 120x100)


  @override
  Future<void> onLoad() async {
    // Create sprite component separately
    final spriteComponent = SpriteComponent(
      sprite: sprite,
      size: size,
      anchor: anchor,
    );

    // Add opacity effect to the SPRITE COMPONENT (not this parent)
    spriteComponent.add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.5),
      ),
    );

    add(spriteComponent);
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
    angle += angularSpeed * dt;
    velocity.y += 300 * dt; // Gravity
  }
}