import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/high_score_manager.dart';
import '../../utils/vibration_manager.dart';
import '../constants.dart';
import 'leaderboard_controller.dart';
import 'music_controller.dart';

enum GameType {  threeLives }
enum GameState { playing, paused, gameOver }

class GameController extends GetxController {
  // final AudioPlayer audioPlayer = AudioPlayer();
  final RxInt score = 0.obs;
  final RxInt lives = 3.obs;
  final Rx<GameState> gameState = GameState.playing.obs;
  bool _autoPaused = false;
  final RxString currentMode = ''.obs;
  final RxInt currentHighScore = 0.obs;
  final RxMap<String, int> animalKills = <String, int>{}.obs;
  final RxBool highScoreBroken = false.obs;
  Timer? _highScoreTimer;
  bool _highScoreAlreadyBroken = false;

  @override
  void onClose() {
    // audioPlayer.dispose();
    super.onClose();
  }

  Future<void> startGame(GameType type) async {
    currentMode.value = AppConstants.bruteNinjaHighScore;
    currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
    resetGame();

  }



  // void autoPause() {
  //   if (gameState.value == GameState.playing) {
  //     gameState.value = GameState.paused;
  //     _autoPaused = true;
  //   }
  // }

// Add this to your GameController class
  void togglePause() {
    if (gameState.value == GameState.gameOver) return;

    gameState.value = gameState.value == GameState.playing
        ? GameState.paused
        : GameState.playing;
  }


  void tryResume() {
    if (_autoPaused) {
      _autoPaused = false;
      gameState.value = GameState.playing;
      // Get.dialog(
      //   AlertDialog(
      //     title: Text('Game Paused'),
      //     content: Text('Do you want to resume the game?'),
      //     actions: [
      //       TextButton(
      //         onPressed: () {
      //           Get.back();
      //           resumeGame();
      //         },
      //         child: Text('Resume'),
      //       ),
      //       TextButton(
      //         onPressed: () {
      //           Get.back();
      //           resetGame();
      //           Get.offAllNamed('/');
      //         },
      //         child: Text('Quit'),
      //       ),
      //     ],
      //   ),
      // );
    }
  }

  void resumeGame() {
    gameState.value = GameState.playing;
  }

  Future<void> endGame() async {
    // typ1=live, typ2=bomb

    Future.delayed(Duration(milliseconds: 400)).then((onValue) async {
      if (gameState.value != GameState.gameOver) {
        togglePause();


        // if(typ==1){
        //   musicController.playSfx(AppConstants.gameEndLive);
        // }else{
        //   musicController.playSfx(AppConstants.gameEndBomb);
        // }
        gameState.value = GameState.gameOver;

        await HighScoreManager.saveHighScore(score.value, currentMode.value);
        currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
        LeaderboardController leaderboardController = Get.find<LeaderboardController>();
        String token=await leaderboardController.getToken();

        if(token!=''){
          try {
            await leaderboardController.updateAnimalPoints(animalKills.value);
            await leaderboardController.fetchUserData();
            // Extract remote high score
            int remoteHighScore = leaderboardController.currentUser.value.highestScore;
            int localHighScore = currentHighScore.value;
            // Update remote if local is higher
            if (localHighScore > remoteHighScore) {
              final musicController = Get.find<MusicController>();
              musicController.playSfx(AppConstants.victory);

              await leaderboardController.updateHighScore(
                localHighScore,
              ).then((onValue){
                leaderboardController.fetchUserData();
              });
            }else{
            }
          } catch (e) {
            print('Error updating remote high score: $e');
            Get.snackbar('Error', 'Something went wrong!');
          }
        }else{
          Get.snackbar('Info', 'Login to update points');

        }


      }
    });
  }
  Future<void> resetGame() async {
    score.value = 0;
    lives.value =  AppConstants.initialThreeLives;
    gameState.value = GameState.playing;
    _autoPaused = false;
    highScoreBroken.value = false;
    _highScoreTimer?.cancel();
    _highScoreAlreadyBroken = false;
    currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);


  }

  Future<void> increaseScore(String animalType) async {
    final points = AppConstants.animalScores[animalType] ?? 0;
    score.value += points;
    animalKills[animalType] = (animalKills[animalType] ?? 0) + 1;

    if (!_highScoreAlreadyBroken && score.value > currentHighScore.value) {
      final musicController = Get.find<MusicController>();
      await musicController.playSfx(AppConstants.highScoreSound);
      _highScoreAlreadyBroken = true;
      highScoreBroken.value = true;
      _highScoreTimer?.cancel();
      _highScoreTimer = Timer(Duration(seconds: 2), () => highScoreBroken.value = false);
      currentHighScore.value = score.value;

      // audioPlayer.play(AssetSource(AppConstants.highScoreSound));
    }
  }
  void deductLife() {
    if (gameState.value == GameState.gameOver) return;
    VibrationManager.playerHit();

    lives.value = (lives.value - 1).clamp(0,
        AppConstants.initialThreeLives
    );

    if (lives.value <= 0) {
      endGame();
    }
  }


  Future<void> playSliceSound(String animalType) async {
    final sound = AppConstants.animalSoundAssets[animalType];
    if (sound != null) {
      final musicController = Get.find<MusicController>();
      musicController.playSfx(sound);
    }
  }


  Future<void> playExplosionSound() async {
    // Anywhere in your app
    final musicController = Get.find<MusicController>();
    // await musicController.playSfx(AppConstants.explosionSound);
    musicController.playSfx(AppConstants.explosionSound);

  }



}