import 'package:flame/components.dart';
import '../../core/constants.dart';

class Brute extends SpriteComponent with HasGameRef {
  final Vector2 velocity;
  final String type; // This will contain the full path from AppConstants
  bool _isLoaded = false;
  String get cutAssetPath => type.replaceAll('.png', '_cut.png');
  final bool isBomb;


  Brute({
    required super.position,
    required this.velocity,
    required this.type,
    this.isBomb = false,
  }) : super(size: AppConstants.fruitSize);

  @override
  Future<void> onLoad() async {
    try {
      // sprite = await Sprite.load(type);
      // anchor = Anchor.center;
      // // Verify the path before loading
      // print('Loading Brute asset from: $type');

      sprite = await Sprite.load(type);
      anchor = Anchor.center;
      _isLoaded = true;
    } catch (e) {
      // print('Failed to load Brute sprite: $e');
      // Consider adding a fallback sprite here
      rethrow; // Remove this if you add fallback handling
    }
  }

  Future<void> ensureLoaded() async {
    if (!_isLoaded) {
      await onLoad();
    }
  }

  // Update physics for larger size
  @override
  void update(double dt) {
    super.update(dt);
    velocity.y += AppConstants.gravity * dt * 1.2; // Slightly faster fall
    position += velocity * dt;
    angle += velocity.x * dt * 0.015; // Slower rotation
  }
}