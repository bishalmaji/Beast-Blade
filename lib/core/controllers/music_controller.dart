import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MusicController extends GetxController with WidgetsBindingObserver {
  final RxBool isMusicOn = true.obs;
  bool _wasPlayingBeforePause = false;

  final String bgmPath = 'game_bg.mp3';

  @override
  void onInit() async {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);

    await loadPreferences();
    await FlameAudio.bgm.initialize();

    if (isMusicOn.value) {
      FlameAudio.loopLongAudio(bgmPath); // Handles looping internally
    }
  }

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isMusicOn.value = prefs.getBool('musicEnabled') ?? true;
  }

  Future<void> toggleMusic() async {
    isMusicOn.toggle();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('musicEnabled', isMusicOn.value);

    if (isMusicOn.value) {
      FlameAudio.bgm.play(bgmPath); // Handles looping internally

    } else {
      FlameAudio.bgm.pause();
    }
  }

  Future<void> playSfx(String path) async {
    FlameAudio.play(path); // Plays sound effect instantly
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      if (isMusicOn.value) {
        FlameAudio.bgm.pause();
        _wasPlayingBeforePause = true;
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_wasPlayingBeforePause && isMusicOn.value) {
        FlameAudio.bgm.resume();
      }
      _wasPlayingBeforePause = false;
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    FlameAudio.bgm.stop();
    super.onClose();
  }
}