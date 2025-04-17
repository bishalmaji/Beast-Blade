import 'package:shared_preferences/shared_preferences.dart';

class HighScoreManager {
  static const _timeBasedKey = 'highScoreTime';
  static const _threeLivesKey = 'highScore3Lives';
  static const _fiveLivesKey = 'highScore5Lives';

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
      case 'No Limit':
        return _timeBasedKey;
      case 'Hard':
        return _threeLivesKey;
      case 'Easy':
        return _fiveLivesKey;
      default:
        return _timeBasedKey;
    }
  }
}