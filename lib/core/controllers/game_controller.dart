import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../utils/high_score_manager.dart';
import '../constants.dart';
import 'leaderboard_controller.dart';

enum GameType { timeBased, threeLives, fiveLives }
enum GameState { playing, paused, gameOver }

class GameController extends GetxController {
  final AudioPlayer audioPlayer = AudioPlayer();
  final RxInt score = 0.obs;
  final RxInt lives = 3.obs;
  final Rx<GameState> gameState = GameState.playing.obs;
  bool _autoPaused = false;
  final RxString currentMode = ''.obs;
  final RxInt currentHighScore = 0.obs;
  final RxMap<String, int> animalKills = <String, int>{}.obs;
  // Add these variables
  final RxBool highScoreBroken = false.obs;
  Timer? _highScoreTimer;
  bool _highScoreAlreadyBroken = false;

  @override
  void onClose() {
    audioPlayer.dispose();
    super.onClose();
  }

  Future<void> startGame(GameType type) async {
    currentMode.value = AppConstants.bruteNinjaHighScore;
    currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
    resetGame();

  }



  void autoPause() {
    if (gameState.value == GameState.playing) {
      gameState.value = GameState.paused;
      _autoPaused = true;
      // _countdownTimer?.cancel();
    }
  }

  void tryResume() {
    if (_autoPaused) {
      _autoPaused = false;
      Get.dialog(
        AlertDialog(
          title: Text('Game Paused'),
          content: Text('Do you want to resume the game?'),
          actions: [
            TextButton(
              onPressed: () {
                Get.back();
                resumeGame();
              },
              child: Text('Resume'),
            ),
            TextButton(
              onPressed: () {
                Get.back();
                resetGame();
                Get.offAllNamed('/');
              },
              child: Text('Quit'),
            ),
          ],
        ),
      );
    }
  }

  void resumeGame() {
    gameState.value = GameState.playing;

  }

  // void endGame() async {
  //   if (gameState.value != GameState.gameOver) {
  //     gameState.value = GameState.gameOver;
  //     await HighScoreManager.saveHighScore(score.value, currentMode.value);
  //     currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
  //     await AnimalKillTracker.saveAnimalKills(animalKills.value);
  //
  //   }
  // }

  Future<void> endGame() async {
    if (gameState.value != GameState.gameOver) {
      gameState.value = GameState.gameOver;
      await HighScoreManager.saveHighScore(score.value, currentMode.value);
      currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
      // await AnimalKillTracker.saveAnimalKills(animalKills.value);


        try {
          print("to be updated bradie data=${animalKills.value}");
          LeaderboardController leaderboardController = Get.find<LeaderboardController>();
          await leaderboardController.updateAnimalPoints(animalKills.value);

          // final kills = await AnimalKillTracker.loadAnimalKills();

          // Fetch user data to get remote high score
          await leaderboardController.fetchUserData();
          // await leaderboardController.updateAnimalPoints(kills);

          // Extract remote high score
          int remoteHighScore = leaderboardController.currentUser.value.highestScore;
          int localHighScore = currentHighScore.value;

          // Update remote if local is higher
          if (localHighScore > remoteHighScore) {
            await leaderboardController.updateHighScore(
              localHighScore,
            ).then((onValue){
              leaderboardController.fetchUserData();
            });
          }
        } catch (e) {
          print('Error updating remote high score: $e');
          Get.snackbar('Error', 'Failed to update leaderboard');
        }

    }
  }
  Future<void> resetGame() async {
    score.value = 0;
    lives.value =  AppConstants.initialThreeLives;
    gameState.value = GameState.playing;
    _autoPaused = false;
    // animalKills.value = await AnimalKillTracker.loadAnimalKills();
    highScoreBroken.value = false;
    _highScoreTimer?.cancel();
    _highScoreAlreadyBroken = false; // Reset the flag
    currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);

    print(animalKills.values.first);
    print(animalKills.values);

  }

  void increaseScore(String animalType) {
    final points = AppConstants.animalScores[animalType] ?? 0;
    score.value += points;
    animalKills[animalType] = (animalKills[animalType] ?? 0) + 1;
    // Check for high score break

    // Updated condition
    if (!_highScoreAlreadyBroken && score.value > currentHighScore.value) {
      _highScoreAlreadyBroken = true;
      highScoreBroken.value = true;
      _highScoreTimer?.cancel();
      _highScoreTimer = Timer(Duration(seconds: 2), () => highScoreBroken.value = false);
      audioPlayer.play(AssetSource(AppConstants.highScoreSound));
      // Immediately update current high score display
      currentHighScore.value = score.value;
    }
  }
  void deductLife() {
    if (gameState.value == GameState.gameOver) return;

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
      await audioPlayer.play(AssetSource(sound));
    }
  }

  Future<void> playExplosionSound() async {
    await audioPlayer.play(AssetSource(AppConstants.explosionSound));
  }



}