  import 'package:clash_duo/screens/splash_screen.dart';
import 'package:clash_duo/utils/vibration_manager.dart';
import 'package:flame_audio/flame_audio.dart';
  import 'package:flutter/material.dart';
  import 'package:get/get.dart';
  import 'core/constants.dart';
import 'core/controllers/auth_controller.dart';
  import 'core/controllers/game_controller.dart';
  import 'core/controllers/leaderboard_controller.dart';
import 'core/controllers/music_controller.dart';

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    // await FlameAudio.audioCache.loadAll([
    //   'explosion.mp3',
    //   'game_bg.mp3',
    //   'high_score.mp3',
    //   'victory.mp3',
    //   'game_end_bomb.mp3',
    //   'game_end_live.mp3'
    //
    // ]);
    // await FlameAudio.audioCache.loadAll(AppConstants.animalSoundAssets.values.toList());
    VibrationManager.init(); // Re-check vibration capabilities

    runApp(MyApp());
  }

  class MyApp extends StatelessWidget {

    @override
    Widget build(BuildContext context) {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Brute Ninja',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        initialBinding: AuthBinding(),
        home: SplashScreen(),
      );
    }
  }

  class AuthBinding extends Bindings {
    @override
    void dependencies() {
      Get.lazyPut(() => AuthController());
      Get.lazyPut(() => GameController());
      Get.lazyPut(() => LeaderboardController());
      Get.lazyPut(() => MusicController());
    }
  }

