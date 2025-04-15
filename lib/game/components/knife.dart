// Add this new component file
import 'package:clash_duo/game/fruit_ninja_game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';

class KnifeComponent extends SpriteComponent with HasGameRef<FruitNinjaGame> {
  KnifeComponent() : super(size: Vector2(80, 80), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('knife.png');
    add(RotateEffect.by(
      0.1,
      EffectController(duration: 0.5, repeatCount: 100),
    ));
  }

  void updatePosition(Vector2 newPosition) {
    position = newPosition;
  }
}