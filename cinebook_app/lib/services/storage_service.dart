import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/media_item.dart';

class StorageService {
  static const _itemsKey = 'cinebook_items_v1';
  static const _darkModeKey = 'cinebook_dark_mode_v1';

  static Future<List<MediaItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_itemsKey);
    if (raw == null) return MediaItem.defaultItems();

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => MediaItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MediaItem.defaultItems();
    }
  }

  static Future<void> saveItems(List<MediaItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_itemsKey, encoded);
  }

  static Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  static Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }
}