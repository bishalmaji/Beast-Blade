import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

class VibrationManager {
  // Initialize vibration (check device capability)
  static Future<void> init() async {
    if (await Vibration.hasVibrator() ?? false) {
      if (await Vibration.hasAmplitudeControl() ?? false) {
        // Device supports amplitude control (Android 8.0+)
      }
    }
  }

  // Basic vibration
  static void vibrate([int durationMs = 100]) {
    Vibration.vibrate(duration: durationMs);
  }

  // Pattern vibration (on/off intervals)
  static void patternVibrate(List<int> pattern) {
    Vibration.vibrate(pattern: pattern, intensities: List.filled(pattern.length ~/ 2, 255));
  }

  static void playerHit() {
    Vibration.vibrate(pattern: [0, 100, 50, 100]);
  }
  static void playerPowerUp() {
    Vibration.vibrate(pattern: [0, 50, 50, 50, 50, 50]);
  }
  // Game events
  static Future<void> explosion() async {
    if (await Vibration.hasAmplitudeControl()) {
      Vibration.vibrate(duration: 200, amplitude: 255); // Max intensity
    } else {
      Vibration.vibrate(duration: 200);
    }
  }
  static void gameOver() {
    Vibration.vibrate(pattern: [0, 200, 100, 300]);
  }

  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
    await Vibration.vibrate(duration: 100);
  }

  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
    await Vibration.vibrate(duration: 50);
  }
}