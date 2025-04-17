import 'package:clash_duo/widgets/main_menu2.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/controllers/game_controller.dart';
import 'core/controllers/leaderboard_controller.dart';
import 'widgets/main_menu.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   Get.put(GameController());
//
//   runApp(
//     GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: AppLifecycleWrapper(child: MainMenu2()),
//     ),
//   );
// }
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(GameController());
  Get.put(LeaderboardController());

  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppLifecycleWrapper(child: MainMenu2()),
    ),
  );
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
    } else if (state == AppLifecycleState.resumed) {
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