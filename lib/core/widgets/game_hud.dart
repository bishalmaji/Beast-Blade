

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app_theme.dart';
import '../constants.dart';
import '../controllers/game_controller.dart';
import 'glass_container.dart';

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
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 20, horizontal: 8),
              child: Column(
                children: [
                  SizedBox(height: 15,),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCompactLivesIndicator(controller),
                      _buildScoreSection(controller),
                    ],
                  ),
                  // High Score Badge
                  _buildHighScoreAnimation(),
                  // Positioned(
                  //   right: -8,
                  //   top: -12,
                  //   child: Obx(() => AnimatedSwitcher(
                  //     duration: Duration(milliseconds: 500),
                  //     child: controller.highScoreBroken.value
                  //         ? Container(
                  //       padding: EdgeInsets.all(6),
                  //       decoration: BoxDecoration(
                  //         color: Colors.amber,
                  //         shape: BoxShape.circle,
                  //         boxShadow: [
                  //           BoxShadow(
                  //             color: Colors.amber.withOpacity(0.4),
                  //             blurRadius: 8,
                  //             spreadRadius: 2,
                  //           ),
                  //         ],
                  //       ),
                  //       child: Icon(Icons.stars_rounded,
                  //           color: Colors.white, size: 20),
                  //     )
                  //         : SizedBox.shrink(),
                  //   )),
                  // ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
  // @override
  // Widget build(BuildContext context) {
  //   final controller = Get.find<GameController>();
  //
  //   return Obx(() {
  //     if (controller.gameState.value == GameState.gameOver) {
  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         _showGameOverDialog(context, controller);
  //       });
  //     }
  //
  //     return Stack(
  //       children: [
  //         // Top Status Bar
  //         Positioned(
  //           top: 0,
  //           left: 0,
  //           right: 0,
  //           child: Container(
  //             margin: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
  //             child: Column(
  //               children: [
  //                 Row(
  //                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //                   children: [
  //                     _buildLivesIndicator(controller),
  //                     _buildScoreDisplay(controller),
  //                   ],
  //                 ),
  //                 SizedBox(height: 10),
  //                 _buildHighScoreAnimation(),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ],
  //     );
  //   });
  // }

  Widget _buildHighScoreAnimation() {
    return Obx(() {
      final controller = Get.find<GameController>();
      return AnimatedSwitcher(
        duration: Duration(milliseconds: 800),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
            reverseCurve: Curves.easeInBack,
          ),
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
        child: controller.highScoreBroken.value
            ? Container(
          key: ValueKey('highScore'),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.amber.shade300,
                Colors.orange.shade600,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.stars_rounded, color: Colors.white, size: 28),
              SizedBox(width: 8),
              Text(
                'NEW HIGH SCORE!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.2,
                  shadows: [
                    Shadow(
                      color: Colors.black45,
                      blurRadius: 4,
                      offset: Offset(1, 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            : SizedBox.shrink(key: ValueKey('empty')),
      );
    });
  }
  //
  // Widget _buildLivesIndicator(GameController controller) {
  //   return Container(
  //     padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //     decoration: BoxDecoration(
  //       color: Colors.black.withOpacity(0.3),
  //       borderRadius: BorderRadius.circular(30),
  //       border: Border.all(
  //         color: Colors.white.withOpacity(0.2),
  //         width: 2,
  //       ),
  //     ),
  //     child: Row(
  //       children: List.generate(AppConstants.initialThreeLives, (index) {
  //         final isActive = index < controller.lives.value;
  //         return Padding(
  //           padding: EdgeInsets.symmetric(horizontal: 4),
  //           child: AnimatedSwitcher(
  //             duration: Duration(milliseconds: 300),
  //
  //             child: Icon(
  //               isActive ? Icons.favorite : Icons.favorite_border,
  //               color: isActive ?  Colors.red: Colors.white30,
  //               size: 28,
  //               key: ValueKey<bool>(isActive),
  //             ),
  //           ),
  //         );
  //       }),
  //     ),
  //   );
  // }
  //
  // Widget _buildScoreDisplay(GameController controller) {
  //   return GlassmorphicContainer(
  //     width: 200,
  //     height: 100,
  //     borderRadius: 20,
  //     blur: 15,
  //     border: 2,
  //     linearGradient: LinearGradient(
  //       begin: Alignment.topLeft,
  //       end: Alignment.bottomRight,
  //       colors: [
  //         Colors.white.withOpacity(0.1),
  //         Colors.white.withOpacity(0.05),
  //       ],
  //     ),
  //     borderGradient: LinearGradient(
  //       begin: Alignment.topLeft,
  //       end: Alignment.bottomRight,
  //       colors: [
  //         Colors.white.withOpacity(0.25),
  //         Colors.white.withOpacity(0.05),
  //       ],
  //     ),
  //     child: Padding(
  //       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Text(
  //             'SCORE',
  //             style: TextStyle(
  //               fontSize: 12,
  //               fontWeight: FontWeight.w600,
  //               color: Colors.white70,
  //               letterSpacing: 1.5,
  //             ),
  //           ),
  //           SizedBox(height: 4),
  //           AnimatedSwitcher(
  //             duration: Duration(milliseconds: 300),
  //             transitionBuilder: (child, animation) => ScaleTransition(
  //               scale: animation,
  //               child: FadeTransition(opacity: animation, child: child),
  //             ),
  //             child: Text(
  //               '${controller.score.value}',
  //               key: ValueKey<int>(controller.score.value),
  //               style: TextStyle(
  //                 fontSize: 28,
  //                 fontWeight: FontWeight.w900,
  //                 color: Colors.white,
  //                 letterSpacing: 1.2,
  //                 shadows: [
  //                   Shadow(
  //                     color: Colors.black45,
  //                     blurRadius: 6,
  //                     offset: Offset(2, 2),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }


  Widget _buildCompactLivesIndicator(GameController controller) {
    return Padding(
      padding: const EdgeInsets.only(top: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(AppConstants.initialThreeLives, (index) {
          final isActive = index < controller.lives.value;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 200),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: Icon(
                isActive ? Icons.favorite : Icons.favorite_border,
                color: isActive ? Colors.redAccent : Colors.white30,
                size: 20,
                key: ValueKey<bool>(isActive),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScoreSection(GameController controller) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GlassmorphicContainer(
          width: 160,
          height: 60,
          borderRadius: 10,
          blur: 15,
          border: 1,
          linearGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.1),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderGradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.25),
              Colors.white.withOpacity(0.05),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'SCORE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                AnimatedSwitcher(
                  duration: Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Text(
                    '${controller.score.value}',
                    key: ValueKey<int>(controller.score.value),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 1.1,
                      shadows: [
                      Shadow(
                      color: Colors.black45,
                      blurRadius: 6,
                      offset: Offset(1, 1),
                      ),],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

      ],
    );
  }
  void _showGameOverDialog(BuildContext context, GameController controller) {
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
                  Colors.deepPurple.shade800,
                  Colors.deepPurple.shade900,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
              ],
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'GAME OVER',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        blurRadius: 10,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                if (isNewHighScore)
                  Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              Colors.amber.shade300,
                              Colors.orange.shade600,
                            ],
                          ),
                        ),
                        child: Icon(Icons.emoji_events, size: 60, color: Colors.white),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'NEW RECORD!',
                        style: TextStyle(
                          fontSize: 24,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(height: 16),
                    ],
                  ),
                _buildStatItem(Icons.score, 'Final Score', '${controller.score.value}'),
                _buildStatItem(Icons.leaderboard, 'Best Score', '${controller.currentHighScore.value}'),
                SizedBox(height: 32),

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
                      colors: [Colors.greenAccent, Colors.green],

                    ),
                    _buildDialogButton(
                      context,
                      label: 'Main Menu',
                      icon: Icons.home,
                      colors: [Colors.blueAccent, Colors.blue],

                      onPressed: () {
                        controller.resetGame();
                        Navigator.popUntil(context, (route) => route.isFirst);
                      },
                    ),
                  ],
                ),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                //   children: [
                //     _buildDialogButton(
                //       context,
                //       label: 'Play Again',
                //       icon: Icons.refresh,
                //       colors: [Colors.greenAccent, Colors.green],
                //     ),
                //     _buildDialogButton(
                //       context,
                //       label: 'Main Menu',
                //       icon: Icons.home,
                //       colors: [Colors.blueAccent, Colors.blue],
                //     ),
                //   ],
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white70, size: 24),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildDialogButton(
    BuildContext context, {
      required String label,
      required IconData icon,
      required VoidCallback onPressed,
        required List<Color> colors,
      }) {
  return ElevatedButton.icon(
    icon: Icon(icon, size: 24, color: Colors.white),
    label: Text(label),
    style: ElevatedButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      elevation: 8,
      shadowColor: Colors.black45,
      backgroundColor: colors[1],
      foregroundColor: Colors.white,
      animationDuration: Duration(milliseconds: 300),
      enableFeedback: true,
      side: BorderSide(color: Colors.white30, width: 1),
      textStyle: TextStyle(
        fontWeight: FontWeight.w600,
        letterSpacing: 1.1,
      ),
    ),
    onPressed: onPressed,
  );
}

}