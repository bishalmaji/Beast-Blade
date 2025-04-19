
import 'dart:convert';
import 'dart:math';
import 'package:clash_duo/core/constants.dart';
import 'package:clash_duo/core/widgets/loading_bubble.dart';
import 'package:clash_duo/game/brute_ninja_game.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

import '../app_theme.dart';
import '../core/controllers/game_controller.dart';
import '../core/controllers/leaderboard_controller.dart';
import '../core/models/user_model.dart';
import '../core/widgets/game_hud.dart';
import '../core/widgets/glass_container.dart';
import '../core/widgets/shadow_text.dart';
import '../utils/high_score_manager.dart';
import 'package:lottie/lottie.dart';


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
  final LeaderboardController _leaderboardController = Get.put(LeaderboardController());

  @override
  void initState() {
    super.initState();
    _leaderboardController.fetchLeaderboards();
    _leaderboardController.fetchUserData();
    _controller = VideoPlayerController.asset('assets/video/bg.mp4')
      ..initialize().then((_) {
        _controller.setLooping(true);
        _controller.setVolume(0);
        _controller.play();
        setState(() {});
      });

  }


  late VideoPlayerController _controller;



  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Future<void> _fetchDummyLeaderboard() async {
  //   final response = await http.get(Uri.parse('https://randomuser.me/api/?results=10'));
  //   if (response.statusCode == 200) {
  //     final data = json.decode(response.body);
  //     final random = Random();
  //
  //     setState(() {
  //       leaderboardData = data['results'].map((user) {
  //         final animal = animals[random.nextInt(animals.length)];
  //         final count = random.nextInt(10000) + 500;
  //
  //         return {
  //           'username': '${user['name']['first']} ${user['name']['last']}',
  //           'animal': animal,
  //           'killCount': count,
  //           'picture': user['picture']['medium'],
  //
  //         };
  //       }).toList();
  //     });
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final ThemeData theme = Theme.of(context);

    return Scaffold(

      body: LiquidSwipe(

        pages: [
          _buildMainMenuPage(size, theme),
          _buildAnimalLeaderboardPage(size, theme),
        ],
        liquidController: controller,
        enableSideReveal: true,
        waveType: WaveType.liquidReveal,
      ),
    );
  }

  Widget _buildMainMenuPage(Size size, ThemeData theme) {
    return Container(
      // decoration: BoxDecoration(
      //   image: DecorationImage(
      //     image: AssetImage('assets/images/devil_kitchen_bg.jpeg'),
      //     fit: BoxFit.cover,
      //     colorFilter: ColorFilter.mode(
      //       Colors.black.withOpacity(0.4),
      //       BlendMode.darken,
      //     ),
      //   ),
      // ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.deepPurple.shade800,
            Colors.deepPurple.shade900,
            Colors.black,
          ],
          stops: [0.1, 0.5, 0.9],
        ),
      ),
      child: Stack(
        children: [
          //optional
          // Positioned.fill(
          //   child: Lottie.asset(
          //     'assets/anim/particles.json',
          //     fit: BoxFit.cover,
          //     // opacity: 0.1,
          //   ),
          // ),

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
                ShadowText(
                  'BRUTE NINJA',
                  fontSize: 42,
                  shadowColor: AppTheme.accentColor.withOpacity(0.4),
                  textColor: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
                SizedBox(height: 10),
                ShadowText(
                  'Slice & Dice the Brutes!',
                  fontSize: 18,
                  shadowColor: Colors.black.withOpacity(0.3),
                  textColor: Colors.white70,
                  letterSpacing: 1.5,
                ),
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
      child: SizedBox(
        width: 240,
        height: 240,
        child: Lottie.asset('assets/anim/play2.json', fit: BoxFit.cover),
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
  Widget _buildAdditionalButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 40),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 60,
        borderRadius: 15,
        blur: 20,
        border: 1,
        linearGradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderGradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.3),
            Colors.white.withOpacity(0.1),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(15),
            child: Container(
              padding: const EdgeInsets.all(12),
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
  // void _showInstructionsSheet(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Container(
  //         width: double.infinity,
  //         height: 300,
  //         decoration: BoxDecoration(
  //           gradient: LinearGradient(
  //             begin: Alignment.topCenter,
  //             end: Alignment.bottomCenter,
  //             colors: [
  //               AppTheme.primaryColorDark,
  //               AppTheme.backgroundColor,
  //             ],
  //           ),
  //         ),
  //         child: Column(
  //           children: [
  //             Text('Slice the brutes to score points!'),
  //             Text('Avoid bombs and dangerous items!'),
  //             SizedBox(height: 10),
  //             Text('Use power-ups to gain advantages!'),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
  // void _showModalBottomSheet(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Container(
  //         width: double.infinity,
  //         height: 300,
  //         decoration: BoxDecoration(
  //           gradient: LinearGradient(
  //             begin: Alignment.topCenter,
  //             end: Alignment.bottomCenter,
  //             colors: [
  //               Colors.blueAccent, Colors.blue
  //             ],
  //           ),
  //         ),
  //         child: Column(
  //           children: [
  //             AppBar(
  //               title: const Text('Game Settings',
  //                   style: TextStyle(color: Colors.white)),
  //               centerTitle: true,
  //               backgroundColor: Colors.transparent,
  //               elevation: 0, iconTheme: const IconThemeData(color: Colors.white),
  //             ),
  //             Expanded(
  //               child: ListView(
  //                 padding: EdgeInsets.zero,
  //                 children: [
  //                   SwitchListTile(
  //                     title: const Text('Sound Effects',
  //                         style: TextStyle(color: Colors.white)),
  //                     value: true,
  //                     onChanged: (value) {
  //                       // Placeholder for sound toggle
  //                     },
  //                   ),
  //                   SwitchListTile(
  //                     title: const Text('Vibration',
  //                         style: TextStyle(color: Colors.white)),
  //                     value: true,
  //                     onChanged: (value) {
  //                       // Placeholder for vibration toggle
  //                     },
  //                   ),
  //                   const Divider(color: Colors.white24),
  //                   ListTile(
  //                     title: const Text('Reset Progress',
  //                         style: TextStyle(color: Colors.redAccent)),
  //                     leading: const Icon(Icons.restart_alt, color: Colors.redAccent),
  //                     onTap: () {
  //                       // Placeholder for reset progress
  //                     },
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
  // 2. Update Settings Bottom Sheet (replace existing _showModalBottomSheet)
  void _showModalBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade800.withOpacity(0.95),
              Colors.deepPurple.shade900.withOpacity(0.95),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white54,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text('SETTINGS',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
              SizedBox(height: 30),
              Expanded(
                child: ListView(
                  physics: BouncingScrollPhysics(),
                  children: [
                    _buildSettingsSection('Audio', [
                      _buildSettingsTile(
                        icon: Icons.volume_up,
                        label: 'Sound Effects',
                        value: true,
                      ),
                      _buildSettingsTile(
                        icon: Icons.music_note,
                        label: 'Background Music',
                        value: true,
                      ),
                    ]),
                    _buildSettingsSection('Gameplay', [
                      _buildSettingsTile(
                        icon: Icons.vibration,
                        label: 'Vibration',
                        value: true,
                      ),
                      _buildSettingsTile(
                        icon: Icons.speed,
                        label: 'Performance Mode',
                        value: false,
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// NEW: Helper widget for settings items
  Widget _buildSettingsTile({required IconData icon, required String label, required bool value}) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: SwitchListTile(
        title: Text(label, style: TextStyle(color: Colors.white)),
        value: value,
        secondary: Icon(icon, color: Colors.white70),
        activeColor: AppTheme.accentColor,
        inactiveTrackColor: Colors.white24,
        onChanged: (bool value) {},
      ),
    );
  }
  Widget _buildSettingsSection(String title, List<Widget> tiles) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          ...tiles,
        ],
      ),
    );
  }

// 3. Update Leaderboard Items (modify _buildAnimalLeaderboardItem)
//   Widget _buildAnimalLeaderboardItem(UserAnimalPoints item, int index, int uHighScore, String userName) {
//     final rankColors = [
//       Colors.amber[300]!,
//       Colors.grey[400]!,
//       Colors.brown[300]!,
//       AppTheme.accentColor,
//     ];
//
//     return Container(
//       margin: EdgeInsets.symmetric(vertical: 6, horizontal: 16),
//       child: GlassmorphicContainer(
//         width: double.infinity,
//         height: 60,
//         borderRadius: 15,
//         blur: 20,
//         border: 1,
//         linearGradient: LinearGradient(
//           colors: [
//             Colors.white.withOpacity(0.2),
//             Colors.white.withOpacity(0.05),
//           ],
//         ),
//         borderGradient: LinearGradient(
//           colors: [
//             Colors.white.withOpacity(0.3),
//             Colors.white.withOpacity(0.1),
//           ],
//         ),
//         child: ListTile(
//           leading: CircleAvatar(
//             radius: 24,
//             backgroundColor: rankColors[index % rankColors.length],
//             child: Center(
//               child: Text(
//                 '${index + 1}',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: index == 0 ? 20 : 16,
//                 ),
//               ),
//             ),
//           ),
//           title: Text(
//             item.username,
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: item.username == userName ? FontWeight.bold : FontWeight.normal,
//             ),
//           ),
//           subtitle: Text(
//             '${item.mostKilledAnimalCount} kills',
//             style: TextStyle(color: Colors.white70, fontSize: 12),
//           ),
//           trailing: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Text('SCORE', style: TextStyle(color: Colors.white54, fontSize: 12)),
//               Text(
//                 item.username == userName ? '$uHighScore' : '${item.highestScore}',
//                 style: TextStyle(
//                   color: AppTheme.accentColor,
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

// 4. Update How to Play Sheet (replace existing _showInstructionsSheet)
  void _showInstructionsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade800.withOpacity(0.95),
              Colors.deepPurple.shade900.withOpacity(0.95),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Drag handle
              Center(child: Container(width: 60, height: 4, color: Colors.white54)),
              SizedBox(height: 20),
              Text('HOW TO PLAY', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 30),
              Expanded(
                child: ListView(
                  children: [
                    _buildInstructionStep(
                      icon: Icons.touch_app,
                      title: "Tap & Swipe",
                      description: "Tap to start, swipe to slice enemies",
                    ),
                    _buildInstructionStep(
                      icon: Icons.warning,
                      title: "Avoid Obstacles",
                      description: "Dodge bombs and dangerous objects",
                    ),
                    _buildInstructionStep(
                      icon: Icons.stars,
                      title: "Collect Powerups",
                      description: "Grab bonuses for special abilities",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// NEW: Helper widget for instruction steps
  Widget _buildInstructionStep({required IconData icon, required String title, required String description}) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accentColor, size: 32),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(description, style: TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAnimalLeaderboardItem(UserAnimalPoints item, int index,int uHighScore,String userName) {

    return Container(
      padding: const EdgeInsets.only(left: 20.0,bottom: 10),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 84,
        borderRadius:10,
        blur: 20,
        border: 1,
        linearGradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.2),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderGradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.3),
            Colors.white.withOpacity(0.1),
          ],
        ),
        child: ListTile(
          titleAlignment: ListTileTitleAlignment.top,
          leading: Stack(
            alignment: Alignment.topRight,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.grey.shade300,
                child: ClipOval(
                  child: SizedBox.fromSize(
                    size: const Size(56, 56),
                    child: SvgPicture.network(
                      item.userImage,
                      placeholderBuilder: (context) => const CircularProgressIndicator(),
                      semanticsLabel: 'User Image',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                child: Icon(
                  _getAnimalIcon(item.mostKilledAnimal),
                  size: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          title: Text(
            item.username,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Most killed: ${item.mostKilledAnimal.capitalize}',
                style: const TextStyle(color: Colors.white70),
              ),
              Text(
                '${item.mostKilledAnimalCount} kills',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          trailing: Padding(
            padding: const EdgeInsets.only(right: 10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Score',
                  style: TextStyle(color: Colors.white, fontSize: 12,),
                ),
                Text(
              item.username==userName?'$uHighScore':'${item.highestScore}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.yellow,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  IconData _getAnimalIcon(String animal) {
    switch (animal) {
      case 'horse': return Icons.home_repair_service;
      case 'pig': return Icons.agriculture;
      case 'sheep': return Icons.grass;
      case 'chicken': return Icons.kitesurfing;
      case 'insect': return Icons.bug_report;
      default: return Icons.pets;
    }
  }
  Widget _buildAnimalLeaderboardPage(Size size, ThemeData theme) {
    return Obx(() {
      if (_leaderboardController.isLoading.value) {
        return Center(child: LoadingBubbles());
      }


      // colors: [Colors.greenAccent, Colors.green],
      // colors: [Colors.blueAccent, Colors.blue],
      return Stack(
        children: [
          _controller.value.isInitialized
              ?  SizedBox.expand(
                          child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.deepPurple.shade800,
                        Colors.deepPurple.shade900,
                      ],
                    ),
                  ),
                  // child: VideoPlayer(_controller),
                ),),),)
              : Container(color: Colors.black),


          Stack(
            children: [
              // Live animation and title
              Positioned(
                top: 5,
                left: -5,
                right: 0,
                child: Stack(
                  children: [
                    SizedBox(width: double.infinity, height: 100),
                    Positioned(
                      child: SizedBox(
                        width: 120,
                        child: Lottie.asset('assets/anim/live.json', fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                      left: 95,
                      top: 45,
                      child: Text('Leaderboard', style: TextStyle(color: Colors.white,fontSize: 18)),
                    ),
                  ],
                ),
              ),


              // Leaderboard list
              Positioned(
                top: 95,
                left: 0,
                right: 0,
                bottom: 0,
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: _leaderboardController.animalLeaderboard.length,
                  itemBuilder: (context, index) {
                    final item = _leaderboardController.animalLeaderboard[index];
                    final userHighScore=_leaderboardController.currentUser.value.highestScore;
                    final userName=_leaderboardController.currentUser.value.username;

                    return _buildAnimalLeaderboardItem(item, index,userHighScore,userName);
                  },
                ),
              ),
            ],
          ),


        ],
      );
    });
  }
  int calculateAnimalPoints(Map<String, int> animalPoints) {
    const animalScores = {
      'horse': 200,
      'pig': 150,
      'sheep': 100,
      'chicken': 80,
      'insect': 50,
    };

    return animalPoints.entries.fold(0, (total, entry) {
      return total + (animalScores[entry.key]! * entry.value);
    });
  }


}