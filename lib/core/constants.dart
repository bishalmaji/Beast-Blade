import 'package:flame/components.dart';

class AppConstants {
  static const String bgmPath = 'game_bg.mp3';

  static const String bombImage = 'bomb.png';
  static const String explosionSound = 'explosion.mp3';
  static const String highScoreSound = 'high_score.mp3';

  static const String gameEndBomb = 'game_end_bomb.mp3';
  static const String gameEndLive = 'game_end_live.mp3';
  static const String victory = 'victory.mp3';



  static const Map<String, int> animalScores = {
    horseImage: 200,  // Highest score
    pigImage: 150,
    sheepImage: 100,
    chickenImage: 80,
    insectImage: 50,  // Lowest score
  };


  static const String pigImage = 'pig.png';
  static const String horseImage = 'horse.png';
  static const String chickenImage = 'chicken.png';
  static const String sheepImage = 'sheep.png';
  static const String insectImage = 'insect.png';

  // static const String deadImage = 'dead.png';
  // static const String catSound = 'audio/cat.mp3';
  static const String chickenSound = 'chicken.mp3';
  static const String horseSound = 'horse.mp3';
  static const String insectSound = 'insect.mp3';
  static const String pigSound = 'pig.mp3';
  static const String sheepSound = 'sheep.mp3';


  static const List<String> animalAssets = [pigImage,horseImage,chickenImage, sheepImage,insectImage];

  static const double gravity = 500;
  static Vector2 fruitSize = Vector2(100, 90);


  static const Map<String, String> animalCutAssets = {
    chickenImage: 'dead.png',
    pigImage: 'dead.png',
    horseImage: 'dead.png',
    sheepImage: 'dead.png',
    insectImage: 'dead.png',
  };


  static const Map<String, String> animalSoundAssets = {
    pigImage: pigSound,
    horseImage: horseSound,
    chickenImage: chickenSound,
    sheepImage: sheepSound,
    insectImage: insectSound,
  };

  static const int initialThreeLives = 3;
  static const double horizontalPadding = 30;

  //for sharedpref
  static const String bruteNinjaHighScore="Hard";
  static const String authToken="AUTH_TOKEN";
  static const String username="U_NAME";




}