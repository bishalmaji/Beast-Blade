

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_swipe/liquid_swipe.dart';

import '../app_theme.dart';
import '../core/controllers/game_controller.dart';
import '../core/widgets/game_hud.dart';
import '../game/fruit_ninja_game.dart';
import '../utils/high_score_manager.dart';

class MainMenu extends StatelessWidget {
  final controller = LiquidController();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Scaffold(
      body: LiquidSwipe(
        pages: [
          _buildMainMenuPage(size, theme),
          _buildHighScoresPage(size, theme),
        ],
        liquidController: controller,
        enableSideReveal: true,
        waveType: WaveType.liquidReveal,
      ),
    );
  }

  Widget _buildMainMenuPage(Size size, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/devil_kitchen_bg.jpeg'),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(0.4),
            BlendMode.darken,
          ),
        ),
      ),
      child: Column(
        children: [
          Spacer(flex: 2),
          _buildAnimatedTitle(theme),
          Spacer(),
          _buildModeButtons(theme),
          Spacer(flex: 2),
          _buildNavigationIndicator(),
        ],
      ),
    );
  }

  Widget _buildAnimatedTitle(ThemeData theme) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(seconds: 1),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 50 * (1 - value)),
            child: Text(
              'Laila\'s Rescue\nDevil\'s Kitchen',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontSize: 42,
                color: AppTheme.accentColor,
                shadows: [
                  Shadow(
                    color: AppTheme.accentColor,
                    blurRadius: 20,
                    offset: Offset(0, 0),
                  ),],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeButtons(ThemeData theme) {
    return Column(
      children: [
        _buildGameModeButton(
          title: 'No Limit',
          icon: Icons.timer,
          subtitle: 'Slay ingredients before time runs out!',
          type: GameType.timeBased,
          gradient: LinearGradient(colors: [
            AppTheme.accentColor,
            Colors.deepOrange,
          ]),
        ),
        _buildGameModeButton(
          title: 'Easy',
          icon: Icons.heart_broken,
          subtitle: 'No mistakes allowed! Prove your skills!',
          type: GameType.fiveLives,
          gradient: LinearGradient(colors: [
            Colors.purple,
            Colors.deepPurpleAccent,
          ]),
        ),
        _buildGameModeButton(
          title: 'Hard',
          icon: Icons.favorite,
          subtitle: 'Avoid bombs! 3 strikes and you\'re out!',
          type: GameType.threeLives,
          gradient: LinearGradient(colors: [
            Colors.redAccent,
            Colors.pink,
          ]),
        ),
      ],
    );
  }

  Widget _buildGameModeButton({
    required String title,
    required IconData icon,
    required String subtitle,
    required GameType type,
    required Gradient gradient,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      child: InkWell(
        onTap: () => _startGame(Get.context!, type),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 40, color: Colors.white),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                              color: Colors.black45,
                              blurRadius: 4,
                              offset: Offset(1, 1)),
                        ],
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 30, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDot(0),
        _buildDot(1),
      ],
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: controller.currentPage == index
            ? AppTheme.accentColor
            : Colors.white54,
      ),
    );
  }

  Widget _buildHighScoresPage(Size size, ThemeData theme) {
    return FutureBuilder(
      future: _loadAllHighScores(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColor,
                AppTheme.backgroundColor,
              ],
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: 10,),
              AppBar(
                title: Text('Hall of Flame',style: TextStyle(color: Colors.white),),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.all(20),
                  itemCount: 3,
                  separatorBuilder: (_, __) => Divider(color: Colors.white24),
                  itemBuilder: (context, index) {
                    final mode = ['No Limit',  'Easy','Hard'][index];
                    final score = snapshot.data![mode]!;
                    return _buildHighScoreItem(mode, score);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHighScoreItem(String mode, int score) {
    return ListTile(
      leading: Icon(_getModeIcon(mode), color: Colors.white),
      title: Text(mode, style: TextStyle(color: Colors.white)),
      trailing: Text(
        score.toString(),
        style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.accentColor),
      ),
    );
  }

  IconData _getModeIcon(String mode) {
    switch (mode) {
      case 'No Limit': return Icons.timer;
      case 'Hard': return Icons.favorite;
      case 'Easy': return Icons.heart_broken;
      default: return Icons.videogame_asset;
    }
  }
  Future<Map<String, int>> _loadAllHighScores() async {
    return {
      'No Limit': await HighScoreManager.getHighScore('No Limit'),
      'Hard': await HighScoreManager.getHighScore('Hard'),
      'Easy': await HighScoreManager.getHighScore('Easy'),
    };
  }
  void _startGame(BuildContext context, GameType type) {
    final controller = Get.find<GameController>();
    controller.startGame(type);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: GameWidget(
            game: FruitNinjaGame(),
            overlayBuilderMap: {'hud': (context, game) => GameHUD()},
            initialActiveOverlays: const ['hud'],
          ),
        ),
      ),
    );
  }
}