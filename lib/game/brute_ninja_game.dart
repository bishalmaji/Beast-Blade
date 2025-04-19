
import 'dart:math';
import 'package:clash_duo/core/constants.dart';
import 'package:clash_duo/core/controllers/game_controller.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'components/brute.dart';
import 'components/knife2.dart';
import 'components/slice2.dart';

class BruteNinjaGame extends FlameGame with PanDetector {
  final double horizontalPadding = AppConstants.horizontalPadding;

  final GameController gameController = Get.find();
  final List<Brute> fruits = [];
  final Random _random = Random();
  late Knife2Component knife;


  double gameTime = 0.0;
  static const double maxBombChance = 0.5;
  static const double baseBombChance = 0.1;
  static const double bombChanceIncreaseRate = 0.005;

  static const double baseSpread = 80.0;
  static const double maxSpread = 120.0;
  static const double spreadIncreaseRate = 0.5; // Reaches max in (120-80)/0.5 = 80 seconds

  // static const double baseSpeedFactor = 1.0;
  // static const double maxSpeedFactor = 2.0;
  // static const double speedIncreaseRate = 0.0125; // Reaches max in (2-1)/0.0125 = 80 seconds

  static const double baseSpeedFactor = 1.0;
  static const double maxSpeedFactor = 1.5; // Reduced from 2.0
  static const double speedIncreaseRate = 0.005; // Reduced from 0.0125

  double _gradientAngle = 0;
  final _gradientSpeed = 0.5;
  final _gradientColors = [
    Colors.deepPurple.shade900,
    Colors.indigo.shade900,
    Colors.purple.shade800,
  ];

  @override
  void render(Canvas canvas) {
    // Get proper size conversion from Vector2 to Size
    final screenSize = size.toSize();
    final center = screenSize.center(Offset.zero);

    // Draw animated background
    _drawAnimatedBackground(canvas, screenSize, center);

    // Render game elements on top
    super.render(canvas);
  }
  void _drawAnimatedBackground(Canvas canvas, Size size, Offset center) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final gradient = LinearGradient(
      colors: _gradientColors,
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      transform: GradientRotation(_gradientAngle),
    );

    canvas.drawRect(
      rect,
      Paint()..shader = gradient.createShader(rect),
    );
  }
  @override
  Future<void> onLoad() async {
    Get.put<BruteNinjaGame>(this); // Register with GetX

    await images.loadAll([
      ...AppConstants.animalAssets,
      ...AppConstants.animalCutAssets.values,
      'knife.png',
      AppConstants.bombImage,
    ]);

    knife = Knife2Component();
    add(knife);

    add(TimerComponent(
      period: 1.5,//initial delay
      repeat: true,
      onTick: _spawn,
    ));

    // Listen for game state changes
    ever(gameController.gameState, (GameState state) {
      if (state == GameState.paused) {
        pauseEngine();
      } else if (state == GameState.playing) {
        resumeEngine();
      }
      else if (state == GameState.gameOver) {
        pauseEngine();
      }
    });
  }
  void _spawn() {
    // Calculate current bomb chance
    final bombChance = min(
      baseBombChance + (gameTime * bombChanceIncreaseRate),
      maxBombChance,
    );

    if (_random.nextDouble() < bombChance) {
      _spawnBomb();
    } else {
      _spawnAnimal();
    }
  }

  void _spawnAnimal() {
    final speedFactor = min(
      baseSpeedFactor + (gameTime * speedIncreaseRate),
      maxSpeedFactor,
    );

    final assetPath = AppConstants.animalAssets[
    _random.nextInt(AppConstants.animalAssets.length)];

    // final fruit = Brute(
    //   position: Vector2(
    //     horizontalPadding + _random.nextDouble() * (size.x - 2 * horizontalPadding),
    //     size.y + 50,
    //   ),
    //   velocity: Vector2(
    //     (_random.nextDouble() - 0.5) * 80, // Progressive horizontal spread
    //     (-_random.nextDouble() * 600 - 500) * speedFactor, // Progressive speed
    //   ),
    //   type: assetPath,
    // );
    final fruit = Brute(
      position: Vector2(
        horizontalPadding + _random.nextDouble() * (size.x - 2 * horizontalPadding),
        size.y + 50,
      ),
      velocity: Vector2(
        (_random.nextDouble() - 0.5) * 80,
        // Reduced base velocity components
        (-_random.nextDouble() * 600 - 550) * speedFactor, // Original: 600 & 500
      ),
      type: assetPath,
    );
    add(fruit);
    fruits.add(fruit);
  }


  void _spawnBomb() {
    final bomb = Brute(

      position: Vector2(
        horizontalPadding + _random.nextDouble() * (size.x - 2 * horizontalPadding),
        size.y + 100,
      ),
      velocity: Vector2(
        (_random.nextDouble() - 0.5) * 250,
        -_random.nextDouble() * 600 - 400,
      ),
      type: AppConstants.bombImage,
      isBomb: true,
    );
    add(bomb);
    fruits.add(bomb);
  }


  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (gameController.gameState.value != GameState.playing) return;

    final touchPosition = info.eventPosition.widget;
    knife.updatePosition(touchPosition);
    _checkSlice(touchPosition);
  }

  void _checkSlice(Vector2 position) {
    for (final fruit in fruits.toList()) {
      if (fruit.containsPoint(position)) {
        _sliceFruit(fruit, position);
      }
    }
  }

  void _sliceFruit(Brute fruit, Vector2 position) async {
    if (fruit.isBomb) {
      _handleBombSlice(fruit, position);
    } else {
      _handleAnimalSlice(fruit, position);
    }
  }

  void _handleAnimalSlice(Brute fruit, Vector2 position) async {
    await fruit.ensureLoaded();
    fruit.removeFromParent();
    fruits.remove(fruit);

    addAll(_createSlices(fruit));
    _createSliceParticles(position);

    gameController.increaseScore(fruit.type);
    gameController.playSliceSound(fruit.type);
    _createSlashEffect(position);
  }

  void _handleBombSlice(Brute fruit, Vector2 position) async {
    fruit.removeFromParent();
    fruits.remove(fruit);

    // Bomb explosion effect
    add(ParticleSystemComponent(
      particle: Particle.generate(
        count: 30,
        generator: (i) => AcceleratedParticle(
          acceleration: Vector2(0, 100),
          speed: Vector2(
            _random.nextDouble() * 400 - 200,
            -_random.nextDouble() * 400,
          ),
          position: position.clone(),
          child: CircleParticle(
            radius: 3,
            paint: Paint()..color = Colors.black,
          ),
        ),
      ),
    ));
    gameController.playExplosionSound();

    gameController.endGame();
  }
  void _createSliceParticles(Vector2 position) {
    add(ParticleSystemComponent(
      particle: Particle.generate(
        count: 15,
        generator: (i) => AcceleratedParticle(
          acceleration: Vector2(0, 100),
          speed: Vector2(
            _random.nextDouble() * 200 - 100,
            -_random.nextDouble() * 200,
          ),
          position: Vector2.zero(),
          child: CircleParticle(
            radius: 2,
            paint: Paint()..color = Colors.red,
          ),
        ),
      ),
      position: position.clone(),
    ));
  }

  List<BruteSlice> _createSlices(Brute fruit) {
    if (fruit.isBomb) return [];

    final cutPath = AppConstants.animalCutAssets[fruit.type]!;
    final cutSprite = Sprite(images.fromCache(cutPath));

    return [
      BruteSlice(
        position: fruit.position.clone()..x -= 10,
        velocity: Vector2(-200, -300),
        sprite: cutSprite,
        angularSpeed: -5,
      ),
      BruteSlice(
        position: fruit.position.clone()..x += 10,
        velocity: Vector2(200, -300),
        sprite: cutSprite,
        angularSpeed: 5,
      ),
    ];
  }

  void _createSlashEffect(Vector2 position) {
    add(ParticleSystemComponent(
      particle: Particle.generate(
        count: 5,
        lifespan: 0.3,
        generator: (i) => AcceleratedParticle(
          acceleration: Vector2(0, 100),
          speed: Vector2(
            _random.nextDouble() * 100 - 50,
            -_random.nextDouble() * 100,
          ),
          position: position.clone(),
          child: CircleParticle(
            radius: 3,
            paint: Paint()..color = Colors.red,
          ),
        ),
      ),
    ));
  }


  @override
  void update(double dt) {
    super.update(dt);
    _gradientAngle = (_gradientAngle + dt * _gradientSpeed) % (2 * pi);
    gameTime += dt;

    fruits.removeWhere((fruit) {
      if (fruit.position.y > size.y + 100) {
        if (!fruit.isBomb) {
          gameController.deductLife();
        }
        fruit.removeFromParent();
        return true;
      }
      return false;
    });
  }
}