import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/player_stats.dart';

/// Service for persisting player data to local storage.
class StorageService {
  static const String _statsKey = 'player_stats';
  SharedPreferences? _prefs;

  /// Initialize shared preferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Load player stats from storage
  PlayerStats loadStats() {
    final jsonStr = _prefs?.getString(_statsKey);
    if (jsonStr != null) {
      try {
        final json = jsonDecode(jsonStr) as Map<String, dynamic>;
        return PlayerStats.fromJson(json);
      } catch (_) {
        return PlayerStats();
      }
    }
    return PlayerStats();
  }

  /// Save player stats to storage
  Future<void> saveStats(PlayerStats stats) async {
    final jsonStr = jsonEncode(stats.toJson());
    await _prefs?.setString(_statsKey, jsonStr);
  }

  /// Clear all data
  Future<void> clearAll() async {
    await _prefs?.remove(_statsKey);
  }
}
