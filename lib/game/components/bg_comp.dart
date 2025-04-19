
// Add this new component file
import 'package:clash_duo/game/brute_ninja_game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';

class BgComponent extends SpriteComponent with HasGameRef<BruteNinjaGame> {
  BgComponent() : super(size: Vector2(70, 70), anchor: Anchor.bottomCenter);

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('knife.png');

  }

  void updatePosition(Vector2 newPosition) {
    position = newPosition;
  }
}