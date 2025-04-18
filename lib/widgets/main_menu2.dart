
import 'dart:convert';
import 'dart:math';
import 'package:clash_duo/core/constants.dart';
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
    // _fetchDummyLeaderboard();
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
      child: SizedBox(
        width: 240,
        height: 240,
        child: Lottie.asset('assets/anim/play.json', fit: BoxFit.cover),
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
  Widget _buildAnimalLeaderboardItem(UserAnimalPoints item, int index,int uHighScore,String userName) {

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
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
        return Center(child: CircularProgressIndicator());
      }

      return Stack(
        children: [
          _controller.value.isInitialized
              ?  SizedBox.expand(
                          child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: Container(color:Colors.black,child: Opacity(opacity: 0.4,
                child: VideoPlayer(_controller))),
              ),
                          ),
                        )
              : Container(color: Colors.black),
          Stack(
            children: [
              // Live animation and title
              Positioned(
                top: 30,
                left: 0,
                right: 0,
                child: Stack(
                  children: [
                    SizedBox(width: double.infinity, height: 100),
                    Positioned(
                      left: -18,
                      child: SizedBox(
                        width: 120,
                        height: 120,
                        child: Lottie.asset('assets/anim/live.json', fit: BoxFit.cover),
                      ),
                    ),
                    Positioned(
                      left: 70,
                      top: 25,
                      child: Text('Leaderboard Live', style: TextStyle(color: Colors.white,fontSize: 20)),
                    ),
                  ],
                ),
              ),

              // Leaderboard list
              Positioned(
                top: 100,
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


// Widget _buildBruteSliceLeaderboard(Size size, ThemeData theme) {
//   return Container(
//     decoration: BoxDecoration(
//       gradient: LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [AppTheme.primaryColor, AppTheme.backgroundColor],
//       ),
//     ),
//     child: Column(
//       children: [
//         const SizedBox(height: 20),
//         AppBar(
//           title: const Text('Brute Slice Leaderboard', style: TextStyle(color: Colors.white)),
//           centerTitle: true,
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         Expanded(
//           child: leaderboardData.isEmpty
//               ? const Center(child: CircularProgressIndicator())
//               : ListView.builder(
//             padding: const EdgeInsets.all(10),
//             itemCount: leaderboardData.length,
//             itemBuilder: (context, index) {
//               final item = leaderboardData[index];
//               return _buildBruteLeaderboardItem(item, index);
//             },
//           ),
//         ),
//       ],
//     ),
//   );
// }
//
// Widget _buildBruteLeaderboardItem(Map<String, dynamic> data, int index) {
//   final username = data['username'];
//   final animal = data['animal'];
//   final count = data['killCount'];
//   final userImg = data['picture'] ?? ''; // from API
//
//   return Container(
//     margin: const EdgeInsets.symmetric(vertical: 5),
//
//     child: ListTile(
//       leading: Stack(
//         alignment: Alignment.topRight,
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundImage: NetworkImage(userImg),
//             backgroundColor: Colors.grey.shade300,
//           ),
//           Container(
//             padding: const EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: Colors.white,
//             ),
//             child: Icon(
//               icons[animal] ?? Icons.help,
//               size: 14,
//               color: Colors.black87,
//             ),
//           ),
//         ],
//       ),
//       title: Text(
//         username,
//         style: const TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.bold,
//           fontSize: 16,
//         ),
//       ),
//       subtitle: Text(
//         'Rank (based on point-(based on kill count * acccociated value of brute)#${index + 1} - $animal kills',
//         style: const TextStyle(color: Colors.white70),
//       ),
//       trailing: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           const Text(
//             'Kills',
//             style: TextStyle(color: Colors.white38, fontSize: 12),
//           ),
//           Text(
//             '${(count / 1000).toStringAsFixed(1)}k',
//             style: const TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: AppTheme.accentColor,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
//
// Widget _buildSettingsPage(Size size, ThemeData theme) {
//   return Container(
//     decoration: BoxDecoration(
//       gradient: LinearGradient(
//         begin: Alignment.topCenter,
//         end: Alignment.bottomCenter,
//         colors: [
//           AppTheme.primaryColorDark,
//           AppTheme.backgroundColor,
//         ],
//       ),
//     ),
//     child: Column(
//       children: [
//         AppBar(
//           title: const Text('Game Settings',
//               style: TextStyle(color: Colors.white)),
//           centerTitle: true,
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         Expanded(
//           child: ListView(
//             padding: const EdgeInsets.all(20),
//             children: [
//               SwitchListTile(
//                 title: const Text('Sound Effects',
//                     style: TextStyle(color: Colors.white)),
//                 value: true,
//                 onChanged: (value) {
//                   // Placeholder for sound toggle
//                 },
//               ),
//               SwitchListTile(
//                 title: const Text('Vibration',
//                     style: TextStyle(color: Colors.white)),
//                 value: true,
//                 onChanged: (value) {
//                   // Placeholder for vibration toggle
//                 },
//               ),
//               const Divider(color: Colors.white24),
//               ListTile(
//                 title: const Text('Reset Progress',
//                     style: TextStyle(color: Colors.redAccent)),
//                 leading: const Icon(Icons.restart_alt, color: Colors.redAccent),
//                 onTap: () {
//                   // Placeholder for reset progress
//                 },
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }
}