import 'package:shared_preferences/shared_preferences.dart';

/// Stores the last opened suras (most recent first).
class RecentSurasService {
  static const String _key = 'recent_suras';
  static const int _max = 6;

  static Future<List<int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? const <String>[];
    return saved.map(int.tryParse).whereType<int>().toList();
  }

  static Future<void> add(int suraNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await load();
    list.remove(suraNumber);
    list.insert(0, suraNumber);
    final trimmed = list.take(_max).map((e) => e.toString()).toList();
    await prefs.setStringList(_key, trimmed);
  }
}
