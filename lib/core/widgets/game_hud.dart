

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app_theme.dart';
import '../constants.dart';
import '../controllers/game_controller.dart';

class GameHUD extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GameController>();

    return Obx(() {
      if (controller.gameState.value == GameState.gameOver) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showGameOverDialog(context, controller);
        });
      }

      return Stack(
        children: [
          // Top Status Bar
          Positioned(
            top:30,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryColor.withOpacity(0.9),
                    AppTheme.primaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // // Lives Display
                  if (controller.gameType == GameType.threeLives ||
                      controller.gameType == GameType.fiveLives)
                  _buildLivesIndicator(controller),

                  // Timer/Score Center Display
                  Column(
                    children: [
                      if (controller.gameType == GameType.timeBased)
                        _buildTimeDisplay(controller),
                      _buildScoreDisplay(controller),
                    ],
                  ),

                  // High Score Display
                  _buildHighScoreDisplay(controller),
                ],
              ),
            ),
          ),

          // Combo Multiplier
          // if (controller.comboMultiplier.value > 1)
          //   Positioned(
          //     top: MediaQuery.of(context).size.height * 0.4,
          //     left: 0,
          //     right: 0,
          //     child: Center(
          //       child: Transform.scale(
          //         scale: 1.2,
          //         child: AnimatedContainer(
          //           duration: Duration(milliseconds: 200),
          //           padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          //           decoration: BoxDecoration(
          //             color: Colors.amber.withOpacity(0.9),
          //             borderRadius: BorderRadius.circular(20),
          //             boxShadow: [
          //             BoxShadow(
          //             color: Colors.black26,
          //             blurRadius: 10,
          //             offset: Offset(0, 2),
          //             ),],
          //           ),
          //           child: Text(
          //             '${controller.comboMultiplier.value}x COMBO!',
          //             style: TextStyle(
          //               fontSize: 24,
          //               fontWeight: FontWeight.bold,
          //               color: Colors.white,
          //               shadows: [
          //                 Shadow(
          //                   blurRadius: 4,
          //                   color: Colors.black,
          //                   offset: Offset(2, 2),
          //                 ),
          //               ],
          //             ),
          //           ),
          //         ),
          //       ),
          //     ),
          //   ),
        ],
      );
    });
  }

  Widget _buildLivesIndicator(GameController controller) {
    final totalLives = controller.gameType == GameType.fiveLives
        ? AppConstants.initialFiveLives
        : AppConstants.initialThreeLives;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: List.generate(totalLives, (index) {
          final isActive = index < controller.lives.value;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              child: Icon(
                isActive ? Icons.favorite : Icons.favorite_border,
                color: isActive ? Colors.red[400] : Colors.grey[600],
                size: 32,
                key: ValueKey<bool>(isActive),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTimeDisplay(GameController controller) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: Colors.white, size: 20),
          SizedBox(width: 8),
          Text(
            _formatTime(controller.timeLeft.value),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  blurRadius: 4,
                  color: Colors.black,
                  offset: Offset(2, 2),
                ),
              ],
            ),
          ),
        ],),
    );
  }

  Widget _buildScoreDisplay(GameController controller) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'SCORE',
          style: TextStyle(
            fontSize: 14,
            color: Colors.white70,
            letterSpacing: 1.2,
          ),
        ),
        AnimatedSwitcher(
          duration: Duration(milliseconds: 300),
          child: Text(
            '${controller.score.value}',
            key: ValueKey<int>(controller.score.value),
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              shadows: [
                Shadow(
                  blurRadius: 4,
                  color: Colors.black,
                  offset: Offset(2, 2),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHighScoreDisplay(GameController controller) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[800]!, Colors.blue[600]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'BEST',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          Text(
            '${controller.currentHighScore.value}',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.amber[300],
              shadows: [
                Shadow(
                  blurRadius: 4,
                  color: Colors.black,
                  offset: Offset(2, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showGameOverDialog(BuildContext context, GameController controller) {
    if (controller.gameState.value != GameState.gameOver) return;
    final isNewHighScore = controller.score.value >= controller.currentHighScore.value;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(20),
          child: Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.backgroundColor,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black38,
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'GAME OVER',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.accentColor,
                    shadows: [
                      Shadow(
                          blurRadius: 8,
                          color: Colors.black,
                          offset: Offset(2, 2)),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                if (isNewHighScore)
                  Column(
                    children: [
                      Icon(Icons.emoji_events, size: 60, color: Colors.amber),
                      Text(
                        'NEW RECORD!',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                    ],
                  ),
                Text(
                  'Final Score: ${controller.score.value}',
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
                SizedBox(height: 10),
                Text(
                  'Best Score: ${controller.currentHighScore.value}',
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDialogButton(
                      context,
                      label: 'Play Again',
                      icon: Icons.refresh,
                      onPressed: () {
                        controller.resetGame();
                        Navigator.pop(context);
                      },
                    ),
                    _buildDialogButton(
                      context,
                      label: 'Main Menu',
                      icon: Icons.home,
                      onPressed: () {
                        controller.resetGame();
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDialogButton(
      BuildContext context, {
        required String label,
        required IconData icon,
        required VoidCallback onPressed,
      }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 24,color: Colors.white,),
      label: Text(label),
      style: ElevatedButton.styleFrom(

        backgroundColor: AppTheme.accentColor,
        iconColor: Colors.white,
        foregroundColor: Colors.white,
        textStyle: TextStyle(color: Colors.white),
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 8,
        shadowColor: Colors.black38,
      ),
      onPressed: onPressed,
    );
  }

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }
}