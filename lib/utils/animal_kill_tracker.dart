import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

class AnimalKillTracker {
  static const String _horseKey = 'horse_kills';
  static const String _pigKey = 'pig_kills';
  static const String _sheepKey = 'sheep_kills';
  static const String _chickenKey = 'chicken_kills';
  static const String _insectKey = 'insect_kills';

  static Future<void> saveAnimalKills(Map<String, int> kills) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_horseKey, kills[AppConstants.horseImage] ?? 0);
    await prefs.setInt(_pigKey, kills[AppConstants.pigImage] ?? 0);
    await prefs.setInt(_sheepKey, kills[AppConstants.sheepImage] ?? 0);
    await prefs.setInt(_chickenKey, kills[AppConstants.chickenImage] ?? 0);
    await prefs.setInt(_insectKey, kills[AppConstants.insectImage] ?? 0);
  }

  static Future<Map<String, int>> loadAnimalKills() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      AppConstants.horseImage: prefs.getInt(_horseKey) ?? 0,
      AppConstants.pigImage: prefs.getInt(_pigKey) ?? 0,
      AppConstants.sheepImage: prefs.getInt(_sheepKey) ?? 0,
      AppConstants.chickenImage: prefs.getInt(_chickenKey) ?? 0,
      AppConstants.insectImage: prefs.getInt(_insectKey) ?? 0,
    };
  }
}