
// Add this new component file
import 'package:clash_duo/game/brute_ninja_game.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';

class Knife2Component extends SpriteComponent with HasGameRef<BruteNinjaGame> {
  Knife2Component() : super(size: Vector2(80, 80), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    sprite = await Sprite.load('knife.png');

  }

  void updatePosition(Vector2 newPosition) {
    position = newPosition;
  }
}