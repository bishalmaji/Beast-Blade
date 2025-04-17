
import 'dart:convert';
import 'dart:math';
import 'package:clash_duo/core/constants.dart';
import 'package:clash_duo/game/brute_ninja_game.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:http/http.dart' as http;

import '../app_theme.dart';
import '../core/controllers/game_controller.dart';
import '../core/widgets/game_hud.dart';
import '../utils/high_score_manager.dart';

class MainMenu2 extends StatefulWidget {
  @override
  _MainMenu2State createState() => _MainMenu2State();
}

class _MainMenu2State extends State<MainMenu2> {
  final LiquidController controller = LiquidController();

  List<dynamic> leaderboardData = [];
  final List<String> animals = ['chicken', 'octopus', 'monkey', 'dragon', 'elephant'];
  final Map<String, IconData> icons = {
    'chicken': Icons.kitesurfing,
    'octopus': Icons.directions_boat,
    'monkey': Icons.pets,
    'dragon': Icons.fireplace,
    'elephant': Icons.forest,
  };

  @override
  void initState() {
    super.initState();
    _fetchDummyLeaderboard();
  }

  Future<void> _fetchDummyLeaderboard() async {
    final response = await http.get(Uri.parse('https://randomuser.me/api/?results=10'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final random = Random();

      setState(() {
        leaderboardData = data['results'].map((user) {
          final animal = animals[random.nextInt(animals.length)];
          final count = random.nextInt(10000) + 500;

          return {
            'username': '${user['name']['first']} ${user['name']['last']}',
            'animal': animal,
            'killCount': count,
            'picture': user['picture']['medium'],

          };
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      body: LiquidSwipe(
        pages: [
          _buildMainMenuPage(size, theme),
          _buildHighScoresPage(size, theme),
          _buildBruteSliceLeaderboard(size,theme),
          // _buildSettingsPage(size, theme),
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
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: Image.asset(
                'assets/images/ninja_pattern.png',
                repeat: ImageRepeat.repeat,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            children: [
              const Spacer(flex: 2),
              _buildAnimatedTitle(theme),
              const Spacer(flex: 3),
              _buildCircularPlayButton(),
              const Spacer(flex: 2),
              _buildGameModeButtons(theme),
              const Spacer(flex: 1),
              _buildNavigationIndicator(),
            ],
          ),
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
            child: Column(
              children: [
                Text(
                  'Brute Ninja',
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
                SizedBox(height: 10,),
                Text("Slice & Dice the Brutes!",
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontSize: 16,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: AppTheme.accentColor,
                        blurRadius: 20,
                        offset: Offset(0, 0),
                      ),],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCircularPlayButton() {
    return GestureDetector(
      onTap: () => _startGame(Get.context!, GameType.threeLives),
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Colors.redAccent, Colors.deepOrange],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(Icons.play_arrow, size: 60, color: Colors.white),
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return Transform.rotate(
                  angle: value * 2 * pi,
                  child: child,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white30, width: 2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameModeButtons(ThemeData theme) {
    return Column(
      children: [
        _buildAdditionalButton(
          icon: Icons.leaderboard,
          label: 'Leaderboards',
          onTap: () => controller.animateToPage(page: 1),
        ),
        _buildAdditionalButton(
          icon: Icons.settings,
          label: 'Settings',
          onTap: () => _showModalBottomSheet(context),
        ),
        _buildAdditionalButton(
          icon: Icons.info,
          label: 'How to Play',
          onTap: () => _showInstructionsSheet(context),
        ),
      ],
    );
  }
  void _showModalBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          width: double.infinity,
          height: 300,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColorDark,
                AppTheme.backgroundColor,
              ],
            ),
          ),
          child: Column(
            children: [
              AppBar(
                title: const Text('Game Settings',
                    style: TextStyle(color: Colors.white)),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0, iconTheme: const IconThemeData(color: Colors.white),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    SwitchListTile(
                      title: const Text('Sound Effects',
                          style: TextStyle(color: Colors.white)),
                      value: true,
                      onChanged: (value) {
                        // Placeholder for sound toggle
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Vibration',
                          style: TextStyle(color: Colors.white)),
                      value: true,
                      onChanged: (value) {
                        // Placeholder for vibration toggle
                      },
                    ),
                    const Divider(color: Colors.white24),
                    ListTile(
                      title: const Text('Reset Progress',
                          style: TextStyle(color: Colors.redAccent)),
                      leading: const Icon(Icons.restart_alt, color: Colors.redAccent),
                      onTap: () {
                        // Placeholder for reset progress
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdditionalButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 40),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white30),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: Colors.white),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildHighScoresPage(Size size, ThemeData theme) {
    return FutureBuilder(
      future: _loadHighScore(),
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
              SizedBox(height: 10),
              AppBar(
                title: Text('Brute Ninja Leaderboard', style: TextStyle(color: Colors.white)),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.all(20),
                  children: [
                    _buildHighScoreItem('current User Name', snapshot.data!),
                  ],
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
      leading: Icon(Icons.favorite, color: Colors.white),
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

  Future<int> _loadHighScore() async {
    return await HighScoreManager.getHighScore(AppConstants.bruteNinjaHighScore);
  }

  Widget _buildBruteSliceLeaderboard(Size size, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.primaryColor, AppTheme.backgroundColor],
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          AppBar(
            title: const Text('Brute Slice Leaderboard', style: TextStyle(color: Colors.white)),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          Expanded(
            child: leaderboardData.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: leaderboardData.length,
              itemBuilder: (context, index) {
                final item = leaderboardData[index];
                return _buildBruteLeaderboardItem(item, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBruteLeaderboardItem(Map<String, dynamic> data, int index) {
    final username = data['username'];
    final animal = data['animal'];
    final count = data['killCount'];
    final userImg = data['picture'] ?? ''; // from API

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      // decoration: BoxDecoration(
      //   color: Colors.white.withOpacity(0.05),
      //   borderRadius: BorderRadius.circular(15),
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.black.withOpacity(0.3),
      //       blurRadius: 8,
      //       offset: Offset(0, 4),
      //     ),
      //   ],
      // ),
      child: ListTile(
        // contentPadding: const EdgeInsets.all(12),
        leading: Stack(
          alignment: Alignment.topRight,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: NetworkImage(userImg),
              backgroundColor: Colors.grey.shade300,
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              child: Icon(
                icons[animal] ?? Icons.help,
                size: 14,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        title: Text(
          username,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          'Rank (based on point-(based on kill count * acccociated value of brute)#${index + 1} - $animal kills',
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Kills',
              style: TextStyle(color: Colors.white38, fontSize: 12),
            ),
            Text(
              '${(count / 1000).toStringAsFixed(1)}k',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.accentColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsPage(Size size, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primaryColorDark,
            AppTheme.backgroundColor,
          ],
        ),
      ),
      child: Column(
        children: [
          AppBar(
            title: const Text('Game Settings',
                style: TextStyle(color: Colors.white)),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SwitchListTile(
                  title: const Text('Sound Effects',
                      style: TextStyle(color: Colors.white)),
                  value: true,
                  onChanged: (value) {
                    // Placeholder for sound toggle
                  },
                ),
                SwitchListTile(
                  title: const Text('Vibration',
                      style: TextStyle(color: Colors.white)),
                  value: true,
                  onChanged: (value) {
                    // Placeholder for vibration toggle
                  },
                ),
                const Divider(color: Colors.white24),
                ListTile(
                  title: const Text('Reset Progress',
                      style: TextStyle(color: Colors.redAccent)),
                  leading: const Icon(Icons.restart_alt, color: Colors.redAccent),
                  onTap: () {
                    // Placeholder for reset progress
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildDot(0),
        _buildDot(1),
        _buildDot(2),
      ],
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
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




  void _startGame(BuildContext context, GameType type) {
    final controller = Get.find<GameController>();
    controller.startGame(type);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          body: GameWidget(
            game: BruteNinjaGame(),
            overlayBuilderMap: {'hud': (context, game) => GameHUD()},
            initialActiveOverlays: const ['hud'],
          ),
        ),
      ),
    );
  }

  void _showInstructionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          width: double.infinity,
          height: 300,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.primaryColorDark,
                AppTheme.backgroundColor,
              ],
            ),
          ),
          child: Column(
            children: [
              Text('Slice the brutes to score points!'),
              Text('Avoid bombs and dangerous items!'),
              SizedBox(height: 10),
              Text('Use power-ups to gain advantages!'),
            ],
          ),
        );
      },
    );
  }

}