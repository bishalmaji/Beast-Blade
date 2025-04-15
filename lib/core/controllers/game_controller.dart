



import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../utils/high_score_manager.dart';
import '../constants.dart';

enum GameType { timeBased, threeLives, fiveLives }
enum GameState { playing, paused, gameOver }

class GameController extends GetxController {
  final AudioPlayer audioPlayer = AudioPlayer();
  final RxInt score = 0.obs;
  final RxInt timeLeft = 300.obs; // 5 minutes in seconds
  final RxInt lives = 3.obs;
  final Rx<GameState> gameState = GameState.playing.obs;
  late GameType gameType;
  Timer? _countdownTimer;
  bool _autoPaused = false;
  // Add these new properties
  final RxString currentMode = ''.obs;
  final RxInt currentHighScore = 0.obs;
  @override
  void onClose() {
    audioPlayer.dispose();
    _countdownTimer?.cancel();
    super.onClose();
  }

  Future<void> startGame(GameType type) async {
    gameType = type;
    currentMode.value = _getModeName(type);
    currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
    resetGame();
    // if (gameType == GameType.timeBased) {
    //   _startCountdownTimer();
    // }
  }
  String _getModeName(GameType type) {
    switch (type) {
      case GameType.timeBased:
        return 'Time Based';
      case GameType.threeLives:
        return '3 Lives';
      case GameType.fiveLives:
        return '5 Lives';
    }
  }


  void _startCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (gameState.value == GameState.playing) {
        timeLeft.value--;
        if (timeLeft.value <= 0) {
          endGame();
        }
      }
    });
  }

  void autoPause() {
    if (gameState.value == GameState.playing) {
      gameState.value = GameState.paused;
      _autoPaused = true;
      _countdownTimer?.cancel();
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
    // if (gameType == GameType.timeBased) {
    //   _startCountdownTimer();
    // }
  }

  void endGame() async {
    if (gameState.value != GameState.gameOver) {
      gameState.value = GameState.gameOver;
      await HighScoreManager.saveHighScore(score.value, currentMode.value);
      currentHighScore.value = await HighScoreManager.getHighScore(currentMode.value);
      _countdownTimer?.cancel();
    }
  }
  void resetGame() {
    _countdownTimer?.cancel();
    score.value = 0;
    // lives.value = gameType == GameType.fiveLives
    //     ? AppConstants.initialFiveLives
    //     : AppConstants.initialThreeLives;
    lives.value=AppConstants.initialThreeLives;
    timeLeft.value = 300;
    gameState.value = GameState.playing;
    _autoPaused = false;

    // if (gameType == GameType.timeBased) {
    //   _startCountdownTimer();
    // }
  }

  void increaseScore(String animalType) {
    final points = AppConstants.animalScores[animalType] ?? 0;
    score.value += points;
  }
  void deductLife() {
    if (gameState.value == GameState.gameOver) return;

    lives.value = (lives.value - 1).clamp(0,
        // gameType == GameType.fiveLives
        //     ? AppConstants.initialFiveLives
        //     :
        AppConstants.initialThreeLives
    );

    if (lives.value <= 0) {
      endGame();
    }
  }

  // Update deductBombPenalty
  void deductBombPenalty() {
    if (gameType == GameType.threeLives || gameType == GameType.fiveLives) {
      deductLife();
    } else {
      score.value += AppConstants.bombPenalty;
    }
    score.value = score.value.clamp(0, 999999);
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
  // void increaseScore(String animalType) {
  //   final points = AppConstants.animalScores[animalType] ?? 0;
  //   score.value += points;
  // }
  //
  // void deductBombPenalty() {
  //   score.value += AppConstants.bombPenalty;
  // }
}