import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveStorageService {
  static const String configBoxName = 'app_config_box';
  static const String _keyConfigData = 'config_json_data';
  static const String _keyLastSynced = 'config_last_synced_at';

  Box? _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(configBoxName);
  }

  Box get _configBox {
    if (_box == null || !_box!.isOpen) {
      throw StateError(
        'Hive box "$configBoxName" is not initialized. Call init() first.',
      );
    }
    return _box!;
  }

  Future<void> saveConfig(Map<String, dynamic> configJson) async {
    try {
      final jsonStr = jsonEncode(configJson);
      await _configBox.put(_keyConfigData, jsonStr);
      await _configBox.put(_keyLastSynced, DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error saving config to Hive: $e');
    }
  }

  Map<String, dynamic>? getCachedConfig() {
    try {
      final raw = _configBox.get(_keyConfigData);
      if (raw == null) return null;
      if (raw is String) {
        return jsonDecode(raw) as Map<String, dynamic>;
      } else if (raw is Map) {
        return Map<String, dynamic>.from(raw);
      }
      return null;
    } catch (e) {
      debugPrint('Error reading config from Hive: $e');
      return null;
    }
  }

  DateTime? getLastSyncedTime() {
    try {
      final timeStr = _configBox.get(_keyLastSynced) as String?;
      if (timeStr != null) {
        return DateTime.tryParse(timeStr);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> clearConfig() async {
    await _configBox.delete(_keyConfigData);
    await _configBox.delete(_keyLastSynced);
  }
}
