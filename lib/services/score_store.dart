import 'package:shared_preferences/shared_preferences.dart';

/// Sab games mein se sab se kam attempts (best score) save karta hai.
/// 0 ka matlab abhi tak koi game jeeta nahi gaya.
class ScoreStore {
  static const String _key = 'best_score';

  static Future<int> loadBest() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_key) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Agar `attempts` pehle se behtar hain to save karta hai.
  /// Hamesha mojooda best score wapas karta hai.
  static Future<int> saveIfBetter(int attempts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getInt(_key) ?? 0;
      if (current == 0 || attempts < current) {
        await prefs.setInt(_key, attempts);
        return attempts;
      }
      return current;
    } catch (_) {
      return attempts;
    }
  }
}
