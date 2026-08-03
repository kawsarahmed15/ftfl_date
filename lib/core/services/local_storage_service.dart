import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class LocalStorageService {
  late Box _prefsBox;
  late Box _swipesBox;
  late Box _chatBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _prefsBox = await Hive.openBox('preferences');
    _swipesBox = await Hive.openBox('swipes');
    _chatBox = await Hive.openBox('chat_history');
  }

  // Preferences: Filters & Boost
  Map<String, dynamic> getFilters() {
    final filtersJson = _prefsBox.get('filters', defaultValue: null);
    if (filtersJson != null) {
      return Map<String, dynamic>.from(jsonDecode(filtersJson));
    }
    return {
      'gender': 'All',
      'minAge': 18.0,
      'maxAge': 50.0,
      'maxDistance': 15.0,
    };
  }

  Future<void> saveFilters(Map<String, dynamic> filters) async {
    await _prefsBox.put('filters', jsonEncode(filters));
  }

  bool isBoostActive() {
    final endTimeStr = _prefsBox.get('boost_end_time');
    if (endTimeStr != null) {
      final endTime = DateTime.parse(endTimeStr);
      if (endTime.isAfter(DateTime.now())) {
        return true;
      }
    }
    return false;
  }

  String? getBoostRemaining() {
    final endTimeStr = _prefsBox.get('boost_end_time');
    if (endTimeStr != null) {
      final endTime = DateTime.parse(endTimeStr);
      final diff = endTime.difference(DateTime.now());
      if (diff.isNegative) return null;
      
      final min = diff.inMinutes;
      final sec = diff.inSeconds % 60;
      return "${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}";
    }
    return null;
  }

  Future<void> setBoostActive(bool active) async {
    if (active) {
      final endTime = DateTime.now().add(const Duration(minutes: 30));
      await _prefsBox.put('boost_end_time', endTime.toIso8601String());
    } else {
      await _prefsBox.delete('boost_end_time');
    }
  }

  // Dark Mode preference
  bool isDarkMode() {
    return _prefsBox.get('dark_mode', defaultValue: false) as bool;
  }

  Future<void> setDarkMode(bool isDark) async {
    await _prefsBox.put('dark_mode', isDark);
  }

  // Swiped Profiles
  List<String> getSwipedIds() {
    return List<String>.from(_swipesBox.get('swiped_ids', defaultValue: <String>[]));
  }

  Future<void> saveSwipedId(String id) async {
    final ids = getSwipedIds();
    if (!ids.contains(id)) {
      ids.add(id);
      await _swipesBox.put('swiped_ids', ids);
    }
  }

  Future<void> clearSwipes() async {
    await _swipesBox.delete('swiped_ids');
  }

  // Chat History
  List<Map<String, dynamic>> getChatHistory(String userId) {
    final historyJson = _chatBox.get('chat_$userId', defaultValue: null);
    if (historyJson != null) {
      final list = jsonDecode(historyJson) as List;
      return list.map((item) => Map<String, dynamic>.from(item)).toList();
    }
    return [];
  }

  Future<void> saveChatMessage(String userId, Map<String, dynamic> message) async {
    final current = getChatHistory(userId);
    current.add(message);
    await _chatBox.put('chat_$userId', jsonEncode(current));
  }
}
