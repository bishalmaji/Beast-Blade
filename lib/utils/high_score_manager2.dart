
import 'package:clash_duo/core/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HighScoreManager2 {
  static const _bnHighScoreKey = AppConstants.bruteNinjaHighScore;

  static Future<void> saveHighScore(int score, String mode) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _getKeyForMode(mode);
    final currentHigh = prefs.getInt(key) ?? 0;
    if (score > currentHigh) {
      await prefs.setInt(key, score);
    }
  }

  static Future<int> getHighScore(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_getKeyForMode(mode)) ?? 0;
  }

  static String _getKeyForMode(String mode) {
    switch (mode) {
      case AppConstants.bruteNinjaHighScore:
        return _bnHighScoreKey;
      default:
        return _bnHighScoreKey;
    }
  }
}