
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _bestScoreKey =
      'color_match_rush_best_score';

  static const String _profileNameKey =
      'color_match_rush_profile_name';

  static const String _oldProfileNameKey =
      'color_match_rush_player_name';

  // CLASSIC RUSH PERSONAL BEST

  static Future<int> getBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_bestScoreKey) ?? 0;
  }

  static Future<bool> saveBestScore(int score) async {
    final prefs = await SharedPreferences.getInstance();

    final currentBest = prefs.getInt(_bestScoreKey) ?? 0;

    if (score > currentBest) {
      await prefs.setInt(_bestScoreKey, score);
      return true;
    }

    return false;
  }

  static Future<void> resetBestScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_bestScoreKey);
  }

  // GAME MODE PERSONAL BEST

  static Future<int> getModeBestScore(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_modeKey(mode)) ?? 0;
  }

  static Future<bool> saveModeBestScore(
    String mode,
    int score,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final key = _modeKey(mode);
    final currentBest = prefs.getInt(key) ?? 0;

    if (score > currentBest) {
      await prefs.setInt(key, score);
      return true;
    }

    return false;
  }

  static String _modeKey(String mode) {
    return 'color_match_rush_best_${mode.toLowerCase().replaceAll(' ', '_')}';
  }

  // PROFILE NAME

  static Future<String> getProfileName() async {
    final prefs = await SharedPreferences.getInstance();

    final currentName = prefs.getString(_profileNameKey);

    if (currentName != null && currentName.trim().isNotEmpty) {
      return currentName.trim();
    }

    final oldName = prefs.getString(_oldProfileNameKey);

    if (oldName != null && oldName.trim().isNotEmpty) {
      final recoveredName = oldName.trim();

      await prefs.setString(
        _profileNameKey,
        recoveredName,
      );

      return recoveredName;
    }

    return 'COLOR CHAMPION';
  }

  static Future<void> saveProfileName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanName = name.trim();

    await prefs.setString(
      _profileNameKey,
      cleanName,
    );

    await prefs.setString(
      _oldProfileNameKey,
      cleanName,
    );
  }
}
