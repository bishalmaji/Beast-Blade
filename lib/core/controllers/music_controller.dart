// core/controllers/music_controller.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MusicController extends GetxController with WidgetsBindingObserver {
  // Background music player
  final AudioPlayer _bgmPlayer = AudioPlayer();

  // Separate player for sound effects
  final AudioPlayer _sfxPlayer = AudioPlayer();

  final RxBool isMusicOn = true.obs;
  final String bgmPath = 'audio/game_bg.mp3';
  bool _wasPlayingBeforePause = false;

  @override
  void onInit() async {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    await _initializeAudio();
  }

  Future<void> _initializeAudio() async {
    await loadPreferences();
    await _bgmPlayer.setSourceAsset(bgmPath);
    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);

    if (isMusicOn.value) {
      await _bgmPlayer.resume();
    }

    // Configure SFX player
    await _sfxPlayer.setReleaseMode(ReleaseMode.release);
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isMusicOn.value = prefs.getBool('musicEnabled') ?? true;
  }

  Future<void> playStartMusic() async {
    isMusicOn.toggle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('musicEnabled', isMusicOn.value);

    if (isMusicOn.value) {
      await _bgmPlayer.play(AssetSource(bgmPath));
    } else {
      await _bgmPlayer.pause();
    }
  }

  Future<void> toggleMusic() async {
    isMusicOn.toggle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('musicEnabled', isMusicOn.value);

    if (isMusicOn.value) {
      await _bgmPlayer.resume();
    } else {
      await _bgmPlayer.pause();
    }
  }

  // New method to play sound effects
  Future<void> playSfx(String path) async {
    await _sfxPlayer.stop();
    await _sfxPlayer.play(AssetSource(path));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        if (_bgmPlayer.state == PlayerState.playing) {
          _wasPlayingBeforePause = true;
          _bgmPlayer.pause();
        }
        break;
      case AppLifecycleState.resumed:
        if (_wasPlayingBeforePause && isMusicOn.value) {
          _bgmPlayer.resume();
        }
        _wasPlayingBeforePause = false;
        break;
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _bgmPlayer.stop();
        break;
    }
  }


  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _bgmPlayer.dispose();
    _sfxPlayer.dispose();
    super.onClose();
  }
}



