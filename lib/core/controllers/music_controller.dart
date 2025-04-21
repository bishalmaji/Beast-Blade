// import 'package:flame_audio/flame_audio.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// class MusicController extends GetxController with WidgetsBindingObserver {
//   final RxBool isMusicOn = true.obs;
//   bool _wasPlayingBeforePause = false;
//
//   final String bgmPath = 'game_bg.mp3';
//
//   final RxBool isSfxMusicOn = true.obs;
//
//
//   @override
//   void onInit() async {
//     super.onInit();
//     WidgetsBinding.instance.addObserver(this);
//
//     await loadPreferences();
//     await FlameAudio.bgm.initialize();
//
//     if (isMusicOn.value) {
//       FlameAudio.loopLongAudio(bgmPath); // Handles looping internally
//     }
//   }
//
//   Future<void> loadPreferences() async {
//     final prefs = await SharedPreferences.getInstance();
//     isMusicOn.value = prefs.getBool('musicEnabled') ?? true;
//   }
//
//   Future<void> toggleMusic() async {
//     isMusicOn.toggle();
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('musicEnabled', isMusicOn.value);
//
//     if (isMusicOn.value) {
//       FlameAudio.bgm.play(bgmPath); // Handles looping internally
//
//     } else {
//       FlameAudio.bgm.pause();
//     }
//   }
//
//   Future<void> playSfx(String path) async {
//     FlameAudio.play(path); // Plays sound effect instantly
//   }
//
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
//       if (isMusicOn.value) {
//         FlameAudio.bgm.pause();
//         _wasPlayingBeforePause = true;
//       }
//     } else if (state == AppLifecycleState.resumed) {
//       if (_wasPlayingBeforePause && isMusicOn.value) {
//         FlameAudio.bgm.resume();
//       }
//       _wasPlayingBeforePause = false;
//     }
//   }
//
//   @override
//   void onClose() {
//     WidgetsBinding.instance.removeObserver(this);
//     FlameAudio.bgm.stop();
//     super.onClose();
//   }
// }

// music_controller.dart
import 'package:clash_duo/utils/vibration_manager.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class MusicController extends GetxController with WidgetsBindingObserver {
  final RxBool isMusicOn = true.obs;
  final  RxBool isSoundOn = true.obs;
  final RxBool isVibrateOn = true.obs;
  final RxBool isPerformanceOn = true.obs;


  final List<AudioPool> _activeSfxPlayers = [];
  final Map<String, AudioPool> _sfxPools = {};
  // Volume constants
  static const double bgmVolume = 0.6;
  static const double sfxVolume = 0.8;
  int tryCount=1;
  @override
  Future<void> onInit() async {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    await _loadPreferences();
    await _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    // Initialize BGM system
    await FlameAudio.bgm.initialize();

    // Preload all SFX files
    await FlameAudio.audioCache.loadAll([
      AppConstants.explosionSound,
      AppConstants.highScoreSound,
      AppConstants.gameEndBomb,
      AppConstants.gameEndLive,
      AppConstants.victory,
      ...AppConstants.animalSoundAssets.values,
    ]);

    // Create audio pools for SFX that need to be stoppable
    _sfxPools[AppConstants.explosionSound] =
    await FlameAudio.createPool(AppConstants.explosionSound, maxPlayers: 3);

    for (final sound in AppConstants.animalSoundAssets.values) {
      _sfxPools[sound] = await FlameAudio.createPool(sound, maxPlayers: 3);
    }

    // Start BGM if enabled
    if (isMusicOn.value) {
      await FlameAudio.bgm.play(AppConstants.bgmPath, volume: bgmVolume);
      // await FlameAudio.bgm.play(AppConstants.bgmPath);
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isMusicOn.value = prefs.getBool('musicEnabled') ?? true;
    isSoundOn.value = prefs.getBool('soundEnabled') ?? true;
    isVibrateOn.value = prefs.getBool('vibrationEnabled') ?? true;
    isPerformanceOn.value = prefs.getBool('performanceEnabled') ?? true;


  }

  Future<void> toggleMusic() async {
    try{
      isMusicOn.toggle();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('musicEnabled', isMusicOn.value);

      if (isMusicOn.value) {
        await FlameAudio.bgm.resume();
        await FlameAudio.bgm.play(AppConstants.bgmPath,volume: bgmVolume);

      } else {
        await FlameAudio.bgm.pause();
      }
    }catch(e){
      if(tryCount>=2){

      }else{
        await _loadPreferences();
        await _initializeAudio();
        tryCount=tryCount+1;
      }

    }

  }

  Future<void> toggleSound() async {
    isSoundOn.toggle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('soundEnabled', isSoundOn.value);
//
//     if (isSoundOn.value) {
// stopAllSfxAndResumeBgm();
//     }
  }

  Future<void> toggleVibration() async {
    VibrationManager.lightImpact();
    isVibrateOn.toggle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibrationEnabled', isVibrateOn.value);
  }
  Future<void> togglePerformance() async {\

    isPerformanceOn.toggle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('performanceEnabled', isPerformanceOn.value);
  }

  Future<void> playSfx(String path) async {
    final prefs = await SharedPreferences.getInstance();
    bool stat= prefs.getBool("soundEnabled")??isSoundOn.value;
    if(stat){
    final pool = _sfxPools[path];
    if (pool != null) {
      final player = await pool.start(volume: sfxVolume);
      _activeSfxPlayers.add(pool);
    }
  }
  }

  Future<void> playExplosion() async {
    await playSfx(AppConstants.explosionSound);
  }

  Future<void> stopAllSfxAndResumeBgm() async {
    // Stop all active SFX
    for (final player in _activeSfxPlayers) {
      player.dispose();
    }
    _activeSfxPlayers.clear();

    // Restart BGM if needed
    if (isMusicOn.value && !FlameAudio.bgm.isPlaying) {
      await FlameAudio.bgm.play(AppConstants.bgmPath, volume: bgmVolume);

      // await FlameAudio.bgm.play(AppConstants.bgmPath);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        FlameAudio.bgm.pause();
        break;
      case AppLifecycleState.resumed:
        if (isMusicOn.value) {
          FlameAudio.bgm.resume();
        }
        break;
      default:
        break;
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    // stopAllSfxAndResumeBgm();
    FlameAudio.bgm.dispose();
    FlameAudio.audioCache.clearAll();
    super.onClose();
  }
}