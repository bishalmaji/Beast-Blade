  import 'package:clash_duo/core/models/user_model.dart';
import 'package:clash_duo/screens/profile_screen.dart';
import 'package:clash_duo/screens/splash_screen.dart';
import 'package:flutter/material.dart';
  import 'package:get/get.dart';
import 'core/controllers/auth_controller.dart';
  import 'core/controllers/game_controller.dart';
  import 'core/controllers/leaderboard_controller.dart';
import 'core/controllers/music_controller.dart';

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(MyApp());
  }

  class MyApp extends StatelessWidget {

    @override
    Widget build(BuildContext context) {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Beast Blade',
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

