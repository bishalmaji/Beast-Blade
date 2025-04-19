import 'package:clash_duo/screens/auth_screen.dart';
import 'package:clash_duo/screens/otp_screen.dart';
import 'package:clash_duo/screens/splash_screen.dart';
import 'package:clash_duo/utils/animal_kill_tracker.dart';
import 'package:clash_duo/widgets/main_menu2.dart';
import 'package:clash_duo/work.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/controllers/auth_controller.dart';
import 'core/controllers/game_controller.dart';
import 'core/controllers/leaderboard_controller.dart';


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // SharedPreferences prefs = await SharedPreferences.getInstance();
  // String? token = prefs.getString('authToken');

  runApp(MyApp());
}
Future<void> _handleAppClose() async {
  final leaderboardController = Get.find<LeaderboardController>();
  // final kills = await AnimalKillTracker.loadAnimalKills();

  // await leaderboardController.updateAnimalPoints( kills);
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
      home: AppLifecycleWrapper(
        child:WorkScreen(),
      ),
    );
  }
}

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController());
    Get.lazyPut(() => GameController());
    Get.lazyPut(() => LeaderboardController());
  }
}

class AppLifecycleWrapper extends StatefulWidget {
  final Widget child;

  const AppLifecycleWrapper({required this.child});

  @override
  _AppLifecycleWrapperState createState() => _AppLifecycleWrapperState();
}

class _AppLifecycleWrapperState extends State<AppLifecycleWrapper>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = Get.find<GameController>();

    if (state == AppLifecycleState.paused) {
      // App went to background
      controller.autoPause();
    }
    // final leaderboardController = Get.find<LeaderboardController>();
    //
    // if (state == AppLifecycleState.detached) {
    //   print("detach call-=====================");
    //   Future.sync(() async {
    //     final kills = await AnimalKillTracker.loadAnimalKills();
    //     await leaderboardController.updateAnimalPoints( kills);
    //     print("✅ Animal points updated in detached state");
    //   });
    // }

    else if (state == AppLifecycleState.resumed) {
      // App came back to foreground
      if (controller.gameState.value == GameState.paused) {
        controller.tryResume();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}