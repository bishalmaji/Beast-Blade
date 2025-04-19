
import 'package:clash_duo/core/controllers/game_controller.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/widgets/game_hud.dart';
import 'brute_ninja_game.dart';

class GameScreen extends StatelessWidget {
  final BruteNinjaGame game;

  const GameScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;

        final controller = Get.find<GameController>();
        final shouldExit = await showExitConfirmation(context);

        if (shouldExit && context.mounted) {
          controller.resetGame();
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        body: GameWidget(
          game: game,
          overlayBuilderMap: {'hud': (context, game) => GameHUD()},
          initialActiveOverlays: const ['hud'],
        ),
      ),
    );
  }

  Future<bool> showExitConfirmation(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Exit Game?'),
        content: const Text('Progress will be lost. Return to main menu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    ) ?? false;
  }
}