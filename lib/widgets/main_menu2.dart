import 'package:clash_duo/core/widgets/loading_bubble.dart';
import 'package:clash_duo/game/brute_ninja_game.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:liquid_swipe/liquid_swipe.dart';
import '../app_theme.dart';
import '../core/constants.dart';
import '../core/controllers/game_controller.dart';
import '../core/controllers/leaderboard_controller.dart';
import '../core/controllers/music_controller.dart';
import '../core/models/user_model.dart';
import '../core/widgets/glass_container.dart';
import '../core/widgets/shadow_text.dart';
import 'package:lottie/lottie.dart';

import '../game/game_screen.dart';
import '../utils/vibration_manager.dart';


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
   MusicController musicController=Get.find();
  @override
  void initState() {
    // if(!musicController.isMusicOn.value){
    //   musicController.isMusicOn.value=true;
    //   FlameAudio.bgm.play(AppConstants.bgmPath);
    // }
    VibrationManager.init(); // Re-check vibration capabilities

    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _leaderboardController.fetchLeaderboards();
    _leaderboardController.fetchUserData();
  }



  bool isBgMusicOn=true;



  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    super.dispose();
  }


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
    return Stack(
      children: [
        //optional
        Positioned.fill(
          child: Lottie.asset(
            'assets/anim/bg.json',
            fit: BoxFit.cover,
            // opacity: 0.1,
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
        builder: (context) => GameScreen(
          game: BruteNinjaGame(),
        ),
      ),
    );
  }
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
                     Obx(() => _buildSettingsTile(
                        icon: Icons.volume_up,
                        label: 'Sound Effects',
                        value: Get.find<MusicController>().isSoundOn.value,
                        onChanged: (value) =>  Get.find<MusicController>().toggleSound(),
                      ),),
                      Obx(() => _buildSettingsTile(
                        icon: Icons.music_note,
                        label: 'Background Music',
                        value: Get.find<MusicController>().isMusicOn.value,
                        onChanged: (value) =>  Get.find<MusicController>().toggleMusic(),
                      )),
                    ]),
                    _buildSettingsSection('Gameplay', [
                      Obx(() =>  _buildSettingsTile(
                        icon: Icons.vibration,
                        label: 'Vibration',
                        value: Get.find<MusicController>().isVibrateOn.value,
                        onChanged: (value) =>  Get.find<MusicController>().toggleVibration(),
                      ),),
                      _buildSettingsTile(
                        icon: Icons.speed,
                        label: 'Performance Mode',
                        value: false, onChanged: (bool ) {  },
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
  Widget _buildSettingsTile({
    required IconData icon,
    required String label,
    required bool value,
    required Function(bool) onChanged,
  }) {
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
        onChanged: onChanged,
      ),
    );
  }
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
  Widget _buildAnimalLeaderboardPage(Size size, ThemeData theme) {
    return Obx(() {
      if (_leaderboardController.isLoading.value) {
        return Center(child: LoadingBubbles());
      }

      return Stack(
        children: [
          // Replace the FittedBox with a simple Container with gradient
          Container(
            width: double.infinity,
            height: double.infinity,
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
          ),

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
                      child: Text('Leaderboard', style: TextStyle(color: Colors.white, fontSize: 18)),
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
                    final userHighScore = _leaderboardController.currentUser.value.highestScore;
                    final userName = _leaderboardController.currentUser.value.username;

                    return _buildAnimalLeaderboardItem(item, index, userHighScore, userName);
                  },
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  Widget _buildAnimalLeaderboardItem(UserAnimalPoints item, int index, int uHighScore, String userName) {


    return Container(
      padding: const EdgeInsets.only(left: 20.0, bottom: 10, right: 20),
      child: GlassmorphicContainer(
        width: double.infinity,
        height: 90,
        borderRadius: 10,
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Leading avatar section
              Padding(
                padding: const EdgeInsets.only(right: 15.0),
                child: Stack(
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
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child:
                        Text( _getAnimalIcon(item.mostKilledAnimal),style: TextStyle(fontSize: 12),),

                    ),
                  ],
                ),
              ),

              // Middle content section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.username,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Most kill: ${item.mostKilledAnimal.capitalize}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      'Count: ${item.mostKilledAnimalCount} kills',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),

              // Trailing score section
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Brute Ninja Score',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                    Text(
                      item.username == userName ? '$uHighScore' : '${item.highestScore}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.yellow,
                      ),
                    ),
                    Text(
                      '${item.totalAnimalPoints} Points',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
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
  // Widget _buildAnimalLeaderboardItem(UserAnimalPoints item, int index,int uHighScore,String userName) {
  //
  //   return Container(
  //     padding: const EdgeInsets.only(left: 20.0,bottom: 10),
  //     child: GlassmorphicContainer(
  //       width: double.infinity,
  //       height: 90,
  //       borderRadius:10,
  //       blur: 20,
  //       border: 1,
  //       linearGradient: LinearGradient(
  //         colors: [
  //           Colors.white.withOpacity(0.2),
  //           Colors.white.withOpacity(0.05),
  //         ],
  //       ),
  //       borderGradient: LinearGradient(
  //         colors: [
  //           Colors.white.withOpacity(0.3),
  //           Colors.white.withOpacity(0.1),
  //         ],
  //       ),
  //       child: ListTile(
  //         titleAlignment: ListTileTitleAlignment.top,
  //         leading: Stack(
  //           alignment: Alignment.topRight,
  //           children: [
  //             CircleAvatar(
  //               radius: 28,
  //               backgroundColor: Colors.grey.shade300,
  //               child: ClipOval(
  //                 child: SizedBox.fromSize(
  //                   size: const Size(56, 56),
  //                   child: SvgPicture.network(
  //                     item.userImage,
  //                     placeholderBuilder: (context) => const CircularProgressIndicator(),
  //                     semanticsLabel: 'User Image',
  //                     fit: BoxFit.cover,
  //                   ),
  //                 ),
  //               ),
  //             ),
  //             Container(
  //               padding: const EdgeInsets.all(4),
  //               decoration: BoxDecoration(
  //                 shape: BoxShape.circle,
  //                 color: Colors.white,
  //               ),
  //               child: Icon(
  //                 _getAnimalIcon(item.mostKilledAnimal),
  //                 size: 14,
  //                 color: Colors.black87,
  //               ),
  //             ),
  //           ],
  //         ),
  //         title: Text(
  //           item.username,
  //           style: const TextStyle(
  //             color: Colors.white,
  //             fontWeight: FontWeight.bold,
  //             fontSize: 16,
  //           ),
  //         ),
  //         subtitle: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             SizedBox(height:5),
  //             Text(
  //               'Most killed: ${item.mostKilledAnimal.capitalize}',
  //               style: const TextStyle(color: Colors.white70),
  //             ),
  //             Text(
  //               'Count: ${item.mostKilledAnimalCount} kills.',
  //               style: const TextStyle(color: Colors.white70),
  //             ),
  //
  //           ],
  //         ),
  //         trailing: Padding(
  //           padding: const EdgeInsets.only(right: 10.0),
  //           child: Column(
  //             // mainAxisAlignment: MainAxisAlignment.start,
  //             crossAxisAlignment: CrossAxisAlignment.end,
  //             children: [
  //               const Text(
  //                 'Brute Ninja Score',
  //                 style: TextStyle(color: Colors.white, fontSize: 12,),
  //               ),
  //               Text(
  //             item.username==userName?'$uHighScore':'${item.highestScore}',
  //                 style: const TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                   color: Colors.yellow,
  //                 ),
  //               ),
  //               Text(
  //                 '${item.totalAnimalPoints} Points',
  //                 style: const TextStyle(color: Colors.white70, fontSize: 12),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
  // IconData _getAnimalIcon(String animal) {
  //   switch (animal) {
  //     case 'horse': return Icons.home_repair_service;
  //     case 'pig': return Icons.agriculture;
  //     case 'sheep': return Icons.grass;
  //     case 'chicken': return Icons.kitesurfing;
  //     case 'insect': return Icons.bug_report;
  //     default: return Icons.pets;
  //   }
  // }
  String _getAnimalIcon(String animal) {
    switch (animal) {
      case 'horse': return '🐎';
      case 'pig': return '🐖';
      case 'sheep': return '🐑';
      case 'chicken':return '🐓';
      case 'insect': return '🐛';
      default: return '🐔';
    }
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